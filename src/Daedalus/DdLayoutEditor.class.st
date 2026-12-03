"
I edit the `defaultLayout` of a presenter class as a model. I parse the source into a tree of layout nodes over its AST,
make every change by changing the AST (insert, move, remove and wrap nodes, set layout properties and constraints, place
children in a grid or an absolute layout), and give back the formatted source to compile. Nodes are addressed by
paths: the indexes of the node from the root.

### Hierarchy
`Object`
`DdLayoutEditor` (this is me)

### Instance Variables
- _ast_: `OCMethodNode` — the parsed method
- _root_: `DdLayoutNode` — the root of the model

### Public API
- `DdLayoutEditor class>>#forClass:` / `#on:` — an editor of a class or of a source
- `DdLayoutEditor>>#nodeAt:` — the node at a path
- `DdLayoutEditor>>#insertWidget:into:at:`, `#moveAt:toBoxAt:index:`, `#removeAt:`, `#wrapAt:in:` — structural edits
- `DdLayoutEditor>>#set:to:at:` / `#setConstraints:at:` — properties and constraints
- `DdLayoutEditor>>#applyTo:` — compiles the result into a class
"
Class {
	#name : 'DdLayoutEditor',
	#superclass : 'Object',
	#instVars : [
		'ast',
		'root'
	],
	#category : 'Daedalus-Daedalus-Services',
	#package : 'Daedalus',
	#tag : 'Daedalus-Services'
}

{ #category : 'containers' }
DdLayoutEditor class >> containerKinds [
"Kinds of container that can be created, as key -> label"

	^ {
		  (#verticalBox -> 'Vertical box').
		  (#horizontalBox -> 'Horizontal box').
		  (#verticalPaned -> 'Vertical paned').
		  (#horizontalPaned -> 'Horizontal paned').
		  (#grid -> 'Grid').
		  (#absolute -> 'Absolute layout').
		  (#scroll -> 'Scroll').
		  (#overlay -> 'Overlay').
		  (#frame -> 'Frame') }
]

{ #category : 'instance creation' }
DdLayoutEditor class >> forClass: aClass [
	(aClass includesSelector: #defaultLayout) ifFalse: [
		^ self error: aClass name , ' has no defaultLayout of its own' ].
	^ self on: (aClass >> #defaultLayout) sourceCode
]

{ #category : 'containers' }
DdLayoutEditor class >> labelForKind: arg1 [

	| tmp1 |
	^ (tmp1 := self containerKinds
		           detect: [ :arg2 | arg2 key = arg1 ]
		           ifNone: [ ])
		  ifNil: [ arg1 asString ]
		  ifNotNil: [ tmp1 value ]
]

{ #category : 'paths' }
DdLayoutEditor class >> movedPathFor: aSourcePath into: aTargetPath at: anIndex [
"The path of a node after moveAt:toBoxAt:index: with these arguments."

	^ (self shiftedTargetPath: aTargetPath afterRemoving: aSourcePath)
	  , { anIndex }
]

{ #category : 'instance creation' }
DdLayoutEditor class >> on: aSourceString [
	^ self new setSource: aSourceString
]

{ #category : 'paths' }
DdLayoutEditor class >> shiftedTargetPath: aTargetPath afterRemoving: aSourcePath [
"aTargetPath (a container, meant before a node is taken out) as it reads after aSourcePath is
removed: it shifts by one when the removed node sat earlier in the child list of one of its ancestors."

	| parentPath |
	parentPath := aSourcePath allButLast.
	(aTargetPath size > parentPath size and: [
			 (aTargetPath first: parentPath size) = parentPath and: [
				 (aTargetPath at: parentPath size + 1) > aSourcePath last ] ])
		ifFalse: [ ^ aTargetPath ].
	^ aTargetPath copy
		  at: parentPath size + 1
		  put: (aTargetPath at: parentPath size + 1) - 1;
		  yourself
]

{ #category : 'containers' }
DdLayoutEditor class >> sourceForContainerKind: aKind [

	aKind = #verticalBox ifTrue: [
		^ 'SpBoxLayout newTopToBottom spacing: 4; yourself' ].
	aKind = #horizontalBox ifTrue: [
		^ 'SpBoxLayout newLeftToRight spacing: 4; yourself' ].
	aKind = #verticalPaned ifTrue: [
		^ 'SpPanedLayout newTopToBottom positionOfSlider: 0.5; yourself' ].
	aKind = #horizontalPaned ifTrue: [
		^ 'SpPanedLayout newLeftToRight positionOfSlider: 0.5; yourself' ].
	aKind = #grid ifTrue: [
		^ 'SpGridLayout new borderWidth: 0; columnSpacing: 4; rowSpacing: 4; yourself' ].
	aKind = #absolute ifTrue: [
		^ 'DdAbsoluteLayout new removeAll; yourself' ].
	aKind = #scroll ifTrue: [
		^ 'SpScrollableLayout new yourself; yourself' ].
	aKind = #overlay ifTrue: [
		^ 'SpOverlayLayout new yourself; yourself' ].
	aKind = #frame ifTrue: [
		^ 'SpFrameLayout new label: ''Group''; yourself' ].
	^ self error: 'Unknown container kind: ' , aKind printString
]

{ #category : 'containers' }
DdLayoutEditor class >> wrapOnlyKinds [
"Container kinds that only make sense around existing content (one child, or a main child):
created with Wrap, never empty with Add."

	^ #( #scroll #overlay #frame )
]

{ #category : 'containers' }
DdLayoutEditor >> addContainer: arg1 near: arg2 [

	| tmp1 tmp2 tmp3 |
	(self class wrapOnlyKinds includes: arg1) ifTrue: [
			^ self error: (self class labelForKind: arg1)
				  ,
				  ' goes around existing content: select a widget or container and press Wrap' ].
	nil.
	tmp1 := self nodeAt: arg2.
	(tmp1 isKindOf: DdBoxNode) ifTrue: [
			tmp2 := tmp1 children size + 1.
			self insertContainer: arg1 into: arg2 at: tmp2.
			^ arg2 , { tmp2 } ].
	nil.
	arg2 isEmpty ifTrue: [
		^ self error: 'There is no container to add to' ].
	nil.
	tmp3 := arg2 allButLast.
	tmp2 := arg2 last + 1.
	self insertContainer: arg1 into: tmp3 at: tmp2.
	^ tmp3 , { tmp2 }
]

{ #category : 'applying' }
DdLayoutEditor >> applyTo: aClass [
"Compiles the edited source as defaultLayout of aClass. Refuses to compile when the
layout mentions variables the class does not have (the compiler would ask a question)."

	| unknown method |
	unknown := self unknownVariablesIn: aClass.
	unknown isEmpty ifFalse: [
		^ self error: 'Unknown instance variables: ' , (', ' join: unknown) ].
	method := aClass compile: self source.
	method ifNil: [ ^ self error: 'Compilation failed' ].
	^ method
]

{ #category : 'accessing' }
DdLayoutEditor >> boxAt: aPath [
	| node |
	node := self nodeAt: aPath.
	(node isKindOf: DdBoxNode) ifFalse: [
		^ self error: 'Not a box container' ].
	^ node
]

{ #category : 'constraints' }
DdLayoutEditor >> constraintValuesAt: arg1 [

	| tmp1 tmp3 |
	tmp1 := self nodeAt: arg1.
	tmp3 := tmp1 parent.
	tmp3 ifNil: [ ^ nil ] ifNotNil: [ tmp3 ].
	^ tmp1 parent constraintValuesOf: tmp1
]

{ #category : 'private' }
DdLayoutEditor >> dropInnerYourselfIn: aCascade [
	"A yourself that is not the last message of a cascade does nothing. It is dropped as long as the
	cascade keeps at least two messages (with fewer it would no longer be a cascade)."

	| inner |
	[
	inner := aCascade messages allButLast
		         detect: [ :each | each selector = #yourself ]
		         ifNone: [ nil ].
	inner notNil and: [ aCascade messages size > 2 ] ] whileTrue: [
		aCascade messages removeAt: (aCascade messages identityIndexOf: inner) ]

]

{ #category : 'grid' }
DdLayoutEditor >> gridAddMessageFor: anArgumentNode cell: aCell span: aSpanOrNil [
"A detached add:atPoint:[span:] message for anArgumentNode - always the modern selector."

	^ (aSpanOrNil isNil or: [ aSpanOrNil = (1 @ 1) ])
		  ifTrue: [
				  OCMessageNode
					  receiver: (OCVariableNode named: 'layout')
					  selector: #add:atPoint:
					  arguments: {
							  anArgumentNode.
							  (OCParser parseExpression: aCell printString) } ]
		  ifFalse: [
				  OCMessageNode
					  receiver: (OCVariableNode named: 'layout')
					  selector: #add:atPoint:span:
					  arguments: {
							  anArgumentNode.
							  (OCParser parseExpression: aCell printString).
							  (OCParser parseExpression: aSpanOrNil printString) } ]
]

{ #category : 'grid' }
DdLayoutEditor >> gridMessageFor: aNode in: aGrid cell: aCell span: aSpanOrNil [
"The add-message putting aNode at aCell of aGrid. A node already in aGrid keeps its span (when
aSpanOrNil is nil) and its alignment."

	| values |
	values := (aNode parent == aGrid
		           ifTrue: [ aGrid constraintValuesOf: aNode ]
		           ifFalse: [ nil ]) ifNil: [ Dictionary new ].
	values at: #cell put: aCell.
	values
		at: #span
		put: (aSpanOrNil ifNil: [ values at: #span ifAbsent: [ 1 @ 1 ] ]).
	^ aGrid addMessageFor: aNode values: values
]

{ #category : 'grid' }
DdLayoutEditor >> gridOccupantIn: aGrid at: aCell ignoring: aNode [
"The child of aGrid that covers aCell (spans included), other than aNode, or nil."

	^ aGrid children
		  detect: [ :each |
				  each ~~ aNode and: [
						  each gridPosition notNil and: [
								  | position span |
								  position := each gridPosition.
								  span := each gridSpan.
								  (aCell x between: position x and: position x + span x - 1)
									  and: [
									  aCell y between: position y and: position y + span y - 1 ] ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'properties' }
DdLayoutEditor >> indexListOf: aProperty in: aCascade [
"The numbers n of every '<selector> n expand: true' in aCascade, sorted."

	^ ((aCascade messages select: [ :each |
			    each selector = aProperty selector and: [
					    each arguments first isLiteralNode and: [
							    each arguments second isLiteralNode and: [
								    each arguments second value == true ] ] ] ]) collect: [
		   :each | each arguments first value ]) asSortedCollection asArray
]

{ #category : 'absolute' }
DdLayoutEditor >> insertAbsoluteWidget: aVarName into: aPath atPoint: aPositionPoint extent: anExtentOrNil [

	| container detached node |
	container := self nodeAt: aPath.
	(container isKindOf: DdAbsoluteNode) ifFalse: [
		^ self error: 'Not an absolute layout' ].
	detached := anExtentOrNil
		            ifNil: [
				            OCMessageNode
					            receiver: (OCVariableNode named: 'layout')
					            selector: #add:atPoint:
					            arguments: {
							            (OCVariableNode named: aVarName).
							            (OCParser parseExpression:
								             aPositionPoint printString) } ]
		            ifNotNil: [
				            OCMessageNode
					            receiver: (OCVariableNode named: 'layout')
					            selector: #add:atPoint:extent:
					            arguments: {
							            (OCVariableNode named: aVarName).
							            (OCParser parseExpression:
								             aPositionPoint printString).
							            (OCParser parseExpression:
								             anExtentOrNil printString) } ].
	node := DdWidgetNode new
		        addMessage: detached;
		        yourself.
	container insertChildDirectly: node.
	self reparse
]

{ #category : 'containers' }
DdLayoutEditor >> insertContainer: aKind into: aPath at: anIndex [
	| target |
	target := self boxAt: aPath.
	target insertChild: (self newContainerNodeOfKind: aKind) at: anIndex.
	^ self reparse
]

{ #category : 'containers' }
DdLayoutEditor >> insertGridWidget: aVarName into: aPath atPosition: aPositionPoint span: aSpanPointOrNil [

	| grid existing detached node |
	grid := self nodeAt: aPath.
	(grid isKindOf: DdGridNode) ifFalse: [
		^ self error: 'Not a grid container' ].
	existing := grid children
		            detect: [ :each |
				            each constraintArguments notEmpty and: [
						            self
							            sameGridPosition: each constraintArguments first
							            as: aPositionPoint ] ]
		            ifNone: [ nil ].
	existing ifNotNil: [ grid removeChild: existing ].
	detached := aSpanPointOrNil
		            ifNil: [
				            OCMessageNode
					            receiver: (OCVariableNode named: 'layout')
					            selector: #add:atPoint:
					            arguments: {
							            (OCVariableNode named: aVarName).
							            (OCParser parseExpression:
								             aPositionPoint printString) } ]
		            ifNotNil: [
				            OCMessageNode
					            receiver: (OCVariableNode named: 'layout')
					            selector: #add:atPoint:span:
					            arguments: {
							            (OCVariableNode named: aVarName).
							            (OCParser parseExpression:
								             aPositionPoint printString).
							            (OCParser parseExpression:
								             aSpanPointOrNil printString) } ].
	node := DdWidgetNode new
		        addMessage: detached;
		        yourself.
	grid insertChildDirectly: node.
	self reparse
]

{ #category : 'editing' }
DdLayoutEditor >> insertWidget: aVarName into: aPath at: anIndex [
	| target detached node |
	target := self boxAt: aPath.
	"detached message: only its selector and arguments are used by insertChild:at:"
	detached := OCMessageNode
		            receiver: (OCVariableNode named: 'layout')
		            selector: #add:
		            arguments: { (OCVariableNode named: aVarName) }.
	node := DdWidgetNode new
		        addMessage: detached;
		        yourself.
	target insertChild: node at: anIndex.
	self reparse
]

{ #category : 'absolute' }
DdLayoutEditor >> moveAt: aSourcePath toAbsoluteAt: aPath point: aPoint [
"Moves the node to aPoint inside the absolute layout at aPath. A node that already had an
extent in an absolute layout (in any of the forms it can be written in) keeps it."

	| node container extent message |
	node := self nodeAt: aSourcePath.
	container := self nodeAt: aPath.
	(container isKindOf: DdAbsoluteNode) ifFalse: [
		^ self error: 'Not an absolute layout' ].
	node parent ifNil: [ ^ self error: 'Cannot move the root' ].
	(container == node or: [ container isDescendantOf: node ]) ifTrue: [
		^ self error: 'Cannot move a node into itself' ].
	extent := (node parent isKindOf: DdAbsoluteNode)
		          ifTrue: [
				          (node parent constraintValuesOf: node) ifNotNil: [
					          :values | values at: #extent ] ]
		          ifFalse: [ nil ].
	message := container addMessageFor: node values: (Dictionary new
			            at: #position put: aPoint;
			            at: #extent put: extent;
			            yourself).
	node parent removeChild: node.
	node addMessage: message.
	container insertChildDirectly: node.
	self reparse
]

{ #category : 'editing' }
DdLayoutEditor >> moveAt: aSourcePath toBoxAt: aTargetPath index: anIndex [
"Both paths are resolved before any change. anIndex is the position among the
target's children AFTER the moved node has been taken out of its old place."

	| node target maxIndex |
	node := self nodeAt: aSourcePath.
	target := self boxAt: aTargetPath.
	node parent ifNil: [ ^ self error: 'Cannot move the root' ].
	(target == node or: [ target isDescendantOf: node ]) ifTrue: [
		^ self error: 'Cannot move a node into itself' ].
	(node parent == target or: [ target canAcceptChild ]) ifFalse: [
		^ self error: 'The target container cannot hold more children' ].
	maxIndex := node parent == target
		            ifTrue: [ target children size ]
		            ifFalse: [ target children size + 1 ].
	(anIndex between: 1 and: maxIndex) ifFalse: [
		^ self error: 'Index out of range' ].
	node parent removeChild: node.
	target insertChild: node at: anIndex.
	self reparse
]

{ #category : 'grid' }
DdLayoutEditor >> moveAt: aSourcePath toGridAt: aGridPath cell: aCell [
"Moves the node at aSourcePath into the free cell aCell of the grid at aGridPath. A node already
in that grid keeps its span and alignment. A taken cell is refused, not silently replaced."

	| node grid message |
	node := self nodeAt: aSourcePath.
	grid := self nodeAt: aGridPath.
	(grid isKindOf: DdGridNode) ifFalse: [
		^ self error: 'Not a grid container' ].
	node parent ifNil: [ ^ self error: 'Cannot move the root' ].
	(grid == node or: [ grid isDescendantOf: node ]) ifTrue: [
		^ self error: 'Cannot move a node into itself' ].
	(self gridOccupantIn: grid at: aCell ignoring: node) ifNotNil: [
		^ self error: 'That grid cell is already occupied' ].
	message := self
		           gridMessageFor: node
		           in: grid
		           cell: aCell
		           span: nil.
	node parent removeChild: node.
	node addMessage: message.
	grid insertChildDirectly: node.
	self reparse
]

{ #category : 'editing' }
DdLayoutEditor >> moveDownAt: aPath [
	| node |
	node := self nodeAt: aPath.
	node canMoveDown ifFalse: [
		^ self error: 'Cannot move this node down' ].
	^ self moveAt: aPath toBoxAt: aPath allButLast index: aPath last + 1
]

{ #category : 'editing' }
DdLayoutEditor >> moveUpAt: aPath [
	| node |
	node := self nodeAt: aPath.
	node canMoveUp ifFalse: [ ^ self error: 'Cannot move this node up' ].
	^ self moveAt: aPath toBoxAt: aPath allButLast index: aPath last - 1
]

{ #category : 'containers' }
DdLayoutEditor >> newContainerNodeOfKind: aKind [

	| expression detached |
	expression := OCParser parseExpression:
		              (self class sourceForContainerKind: aKind).
	detached := (#( #grid #verticalPaned #horizontalPaned ) includes:
		             aKind)
		            ifTrue: [
				            OCMessageNode
					            receiver: (OCVariableNode named: 'layout')
					            selector: #add:
					            arguments: { expression } ]
		            ifFalse: [
				            OCMessageNode
					            receiver: (OCVariableNode named: 'layout')
					            selector: #add:expand:
					            arguments: {
							            expression.
							            (OCParser parseExpression: 'false') } ].
	^ DdLayoutParser new parseExpression: expression addMessage: detached
]

{ #category : 'accessing' }
DdLayoutEditor >> nodeAt: aPath [
"aPath is an Array of child indexes from the root, e.g. #(3 2) = 2nd child of the 3rd child"
	^ aPath inject: root into: [ :node :i | node children at: i ]
]

{ #category : 'editing' }
DdLayoutEditor >> removeAt: aPath [
	| node |
	node := self nodeAt: aPath.
	node parent ifNil: [ ^ self error: 'Cannot remove the root' ].
	node parent removeChild: node.
	self reparse
]

{ #category : 'properties' }
DdLayoutEditor >> removeMessage: arg1 fromCascade: arg2 [

	arg2 messages size <= 2 ifTrue: [
			arg2 messages add: (OCMessageNode
					 receiver: arg2 receiver copy
					 selector: #yourself
					 arguments: #(  )) ].
	arg2 messages removeAt: (arg2 messages identityIndexOf: arg1)
]

{ #category : 'private' }
DdLayoutEditor >> reparse [
	"The model is a snapshot: after every edit it is rebuilt from the code it now writes."

	self setSource: self source

]

{ #category : 'accessing' }
DdLayoutEditor >> root [
	^ root
]

{ #category : 'private' }
DdLayoutEditor >> sameGridPosition: aFormattedText as: aPoint [

	| cleaned parts |
	cleaned := aFormattedText select: [ :c |
		           c isDigit or: [ #( $@ $- ) includes: c ] ].
	parts := cleaned substrings: '@'.
	parts size = 2 ifFalse: [ ^ false ].
	^ [
		  parts first asInteger = aPoint x and: [
			  parts second asInteger = aPoint y ] ]
		  on: Error
		  do: [ :error | false ]
]

{ #category : 'properties' }
DdLayoutEditor >> set: aProperty to: aValue at: aPath [

	| node cascade index messages |
	node := self nodeAt: aPath.
	node isContainerNode ifFalse: [ ^ self error: 'Not a container' ].
	(node layoutProperties anySatisfy: [ :each |
		 each selector = aProperty selector ]) ifFalse: [
		^ self error: node kindLabel , ' has no property ' , aProperty label ].
	aProperty validate: aValue.
	cascade := node cascade.
	index := cascade messages findFirst: [ :each |
		         aProperty selectors includes: each selector ].
	(cascade messages select: [ :each |
		 aProperty selectors includes: each selector ]) do: [ :each |
		self removeMessage: each fromCascade: cascade ].
	messages := aProperty isIndexList
		            ifTrue: [
				            (aValue ifNil: [ #(  ) ]) asSet asSortedCollection
					            asArray collect: [ :number |
						            OCMessageNode
							            receiver: cascade receiver copy
							            selector: aProperty selector
							            arguments: {
									            (OCParser parseExpression: number printString).
									            (OCParser parseExpression: 'true') } ] ]
		            ifFalse: [
				            (aProperty
					             messageFor: aValue
					             receiver: cascade receiver copy)
					            ifNil: [ #(  ) ]
					            ifNotNil: [ :message | { message } ] ].
	index = 0 ifTrue: [ index := 1 ].
	index := index min: cascade messages size + 1.
	messages reverseDo: [ :message |
			message parent: cascade.
			cascade messages add: message beforeIndex: index ].
	self reparse
]

{ #category : 'absolute' }
DdLayoutEditor >> setAbsoluteBoundsAt: arg1 position: arg2 extent: arg3 [

	| tmp1 |
	tmp1 := self nodeAt: arg1.
	(tmp1 parent isKindOf: DdAbsoluteNode) ifFalse: [
		^ self error: 'Not inside an absolute layout' ].
	tmp1 replaceAddMessageWith: (OCMessageNode
			 receiver: (OCVariableNode named: 'layout')
			 selector: #add:atPoint:extent:
			 arguments: {
					 tmp1 addMessage arguments first.
					 (OCParser parseExpression: arg2 printString).
					 (OCParser parseExpression: arg3 printString) }).
	self reparse
]

{ #category : 'editing' }
DdLayoutEditor >> setBoxSizeAt: arg1 size: arg2 [

	| tmp1 tmp2 |
	tmp1 := self nodeAt: arg1.
	tmp2 := tmp1 parent.
	(tmp2 notNil and: [ tmp2 class == DdBoxNode ]) ifFalse: [
		^ self error: 'Not inside a box layout' ].
	tmp1 replaceAddMessageWith: (OCMessageNode
			 receiver: (OCVariableNode named: 'layout')
			 selector: (tmp2 isHorizontal
					  ifTrue: [ #add:width: ]
					  ifFalse: [ #add:height: ])
			 arguments: {
					 tmp1 addMessage arguments first.
					 (OCParser parseExpression: arg2 printString) }).
	self reparse
]

{ #category : 'constraints' }
DdLayoutEditor >> setConstraints: arg1 at: arg2 [

	| tmp1 tmp2 tmp3 tmp4 tmp5 tmp6 tmp7 tmp9 |
	tmp1 := self nodeAt: arg2.
	tmp2 := tmp1 parent.
	tmp2
		ifNil: [ ^ self error: 'The root layout is not inside a container' ]
		ifNotNil: [ tmp2 ].
	tmp3 := tmp2 constraintPropertiesFor: tmp1.
	tmp3 isEmpty ifTrue: [
			^ self error:
				  'A child of ' , tmp2 kindLabel , ' has no constraints to set' ].
	nil.
	tmp4 := Dictionary new.
	tmp3 do: [ :arg3 |
			| tmp11 |
			tmp11 := arg1 at: arg3 key ifAbsent: [ arg3 default ].
			arg3 validate: tmp11.
			tmp4 at: arg3 key put: tmp11 ].
	(tmp2 isKindOf: DdGridNode) ifTrue: [
			tmp5 := tmp4 at: #cell.
			tmp6 := tmp4 at: #span.
			tmp7 := tmp5 x + tmp6 x - 1.
			tmp5 x to: tmp7 do: [ :tmp8 |
					tmp9 := tmp5 y + tmp6 y - 1.
					tmp5 y to: tmp9 do: [ :tmp10 |
							| tmp13 |
							tmp13 := self
								         gridOccupantIn: tmp2
								         at: tmp8 @ tmp10
								         ignoring: tmp1.
							tmp13 ifNotNil: [
								^ self error: 'That area is taken by another widget' ] ].
					tmp5 y ].
			tmp5 x ].
	tmp1 replaceAddMessageWith: (tmp2 addMessageFor: tmp1 values: tmp4).
	self reparse
]

{ #category : 'grid' }
DdLayoutEditor >> setGridCellAt: aPath position: aCell span: aSpan [
"Gives the grid child at aPath a new cell and span, keeping its alignment. Refused when the new
area overlaps another widget of the same grid."

	| node grid |
	node := self nodeAt: aPath.
	grid := node parent.
	(grid isKindOf: DdGridNode) ifFalse: [
		^ self error: 'Not inside a grid' ].
	(aCell x < 1 or: [ aCell y < 1 ]) ifTrue: [
		^ self error: 'A grid cell starts at 1@1' ].
	aCell x to: aCell x + aSpan x - 1 do: [ :column |
			aCell y to: aCell y + aSpan y - 1 do: [ :row |
					(self gridOccupantIn: grid at: column @ row ignoring: node)
						ifNotNil: [
						^ self error: 'That area is taken by another widget' ] ] ].
	node replaceAddMessageWith: (self
			 gridMessageFor: node
			 in: grid
			 cell: aCell
			 span: aSpan).
	self reparse
]

{ #category : 'grid' }
DdLayoutEditor >> setGridPositionOf: aNode to: aCell [
"Rewrites just aNode's cell, keeping its own span and alignment."

	aNode replaceAddMessageWith: (self
			 gridMessageFor: aNode
			 in: aNode parent
			 cell: aCell
			 span: nil)
]

{ #category : 'grid' }
DdLayoutEditor >> setGridRowsHomogeneousAt: aPath [
"Turns on 'Same height for all rows' for the grid at aPath."

	| grid property |
	grid := self nodeAt: aPath.
	(grid isKindOf: DdGridNode) ifFalse: [
		^ self error: 'Not a grid container' ].
	property := grid layoutProperties detect: [ :each |
		            each selector = #beRowHomogeneous ].
	self set: property to: true at: aPath
]

{ #category : 'editing' }
DdLayoutEditor >> setPanedSliderAt: arg1 position: arg2 [

	| tmp1 tmp2 tmp3 tmp4 |
	tmp1 := self nodeAt: arg1.
	(tmp1 isKindOf: DdPanedNode) ifFalse: [
		^ self error: 'Not a paned layout' ].
	tmp2 := tmp1 cascade.
	tmp3 := OCMessageNode
		        receiver: tmp2 receiver copy
		        selector: #positionOfSlider:
		        arguments: { (OCParser parseExpression: arg2 printString) }.
	tmp3 parent: tmp2.
	tmp4 := tmp2 messages findFirst: [ :arg3 |
		        arg3 selector = #positionOfSlider: ].
	tmp4 = 0
		ifTrue: [ tmp2 messages addFirst: tmp3 ]
		ifFalse: [ tmp2 messages at: tmp4 put: tmp3 ].
	self reparse
]

{ #category : 'initialization' }
DdLayoutEditor >> setSource: aString [

	| candidate reconstructedExpression rebuilt |
	candidate := RBParser parseMethod: aString.
	reconstructedExpression := DdCascadeReconstructor
		                           reconstructedRootSourceFor: candidate.
	ast := candidate.
	reconstructedExpression ifNotNil: [
			[
				rebuilt := RBParser parseMethod:
					           'defaultLayout ^ ' , reconstructedExpression.
				ast := rebuilt ]
				on: Error
				do: [ :error | 
					 ] ].
	root := DdLayoutParser new parseMethodNode: ast
]

{ #category : 'accessing' }
DdLayoutEditor >> source [
	"The edited method as code. A container left with nothing but yourself is written as its plain
	factory (SpBoxLayout newTopToBottom); a yourself in the middle of a cascade is dropped."

	| copy |
	copy := ast copy.
	copy allChildren do: [ :node | node isCascade ifTrue: [ self dropInnerYourselfIn: node ] ].
	(copy allChildren select: [ :node |
		 node isCascade and: [ node messages allSatisfy: [ :each | each selector = #yourself ] ] ]) do: [ :node |
		node parent ifNotNil: [ :parent | parent replaceNode: node withNode: node receiver copy ] ].
	^ copy formattedCode

]

{ #category : 'grid' }
DdLayoutEditor >> swapGridCells: aSourcePath with: aSwapPath [
"Exchanges the cells of the two widgets - each keeps its own span."

	| node other nodeCell otherCell |
	node := self nodeAt: aSourcePath.
	other := self nodeAt: aSwapPath.
	nodeCell := node gridPosition.
	otherCell := other gridPosition.
	(nodeCell isNil or: [ otherCell isNil ]) ifTrue: [
		^ self error: 'Both widgets must already be in a grid to swap cells' ].
	self setGridPositionOf: node to: otherCell.
	self setGridPositionOf: other to: nodeCell.
	self reparse
]

{ #category : 'accessing' }
DdLayoutEditor >> treeString [
	^ root treeString
]

{ #category : 'applying' }
DdLayoutEditor >> unknownVariablesIn: aClass [

	| known |
	known := aClass allInstVarNames collect: [ :each | each asString ].
	^ (root ifNil: [ #(  ) ] ifNotNil: [ :r | r widgetNames ]) reject: [
		  :each | known includes: each asString ]
]

{ #category : 'properties' }
DdLayoutEditor >> valueOf: aProperty at: aPath [

	| node messages found |
	node := self nodeAt: aPath.
	messages := node cascade messages.
	aProperty isIndexList ifTrue: [
		^ self indexListOf: aProperty in: node cascade ].
	aProperty isAlign ifTrue: [
			found := messages
				         detect: [ :each |
				         aProperty selectors includes: each selector ]
				         ifNone: [ ^ #none ].
			^ (found selector asString allButFirst: aProperty selector size)
				  asLowercase asSymbol ].
	aProperty isFlag ifTrue: [
			(messages anySatisfy: [ :each | each selector = aProperty selector ])
				ifTrue: [ ^ true ].
			(messages anySatisfy: [ :each |
				 each selector = aProperty offSelector ]) ifTrue: [ ^ false ].
			^ aProperty default ].
	found := messages
		         detect: [ :each | each selector = aProperty selector ]
		         ifNone: [ ^ node factoryValueFor: aProperty ].
	"Only a literal can be edited in a field; an expression (a variable, a computation) reads as nil."
	^ found arguments first isLiteralNode
		  ifTrue: [ found arguments first value ]
		  ifFalse: [ nil ]
]

{ #category : 'editing' }
DdLayoutEditor >> wrapAt: aPath in: aKind [
	"Replaces the node at aPath with a new container that holds it. The container takes the place
	and the constraints of the node in its parent (expand:, width: ...); the node becomes a plain
	child - in a grid the child of its first cell, in an absolute layout a child at 0 @ 0.
	Answers aPath, where the container now is."

	| node parent index container originalMessage containerMessage plainMessage isGrid isAbsolute |
	node := self nodeAt: aPath.
	parent := node parent.
	parent ifNil: [ ^ self error: 'Cannot wrap the root' ].
	index := parent children identityIndexOf: node.
	container := self newContainerNodeOfKind: aKind.
	isGrid := container isKindOf: DdGridNode.
	isAbsolute := container isKindOf: DdAbsoluteNode.
	originalMessage := node addMessage.
	parent removeChild: node.
	containerMessage := OCMessageNode
		                    receiver: (OCVariableNode named: 'layout')
		                    selector: originalMessage selector
		                    arguments: { container addMessage arguments first }
			                    , originalMessage arguments allButFirst asArray.
	container addMessage: containerMessage.
	plainMessage := isGrid
		                ifTrue: [
			                self
				                gridAddMessageFor: originalMessage arguments first
				                cell: 1 @ 1
				                span: nil ]
		                ifFalse: [
			                isAbsolute
				                ifTrue: [
					                OCMessageNode
						                receiver: (OCVariableNode named: 'layout')
						                selector: #add:atPoint:
						                arguments: {
								                originalMessage arguments first.
								                (OCParser parseExpression: '0 @ 0') } ]
				                ifFalse: [
					                OCMessageNode
						                receiver: (OCVariableNode named: 'layout')
						                selector: #add:
						                arguments: { originalMessage arguments first } ] ].
	node addMessage: plainMessage.
	parent insertChild: container at: index.
	(isGrid or: [ isAbsolute ])
		ifTrue: [ container insertChildDirectly: node ]
		ifFalse: [ container insertChild: node at: 1 ].
	self reparse.
	^ aPath

]
