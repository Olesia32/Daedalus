"
I am the abstract node of the layout model: the tree that `DdLayoutParser` builds from `defaultLayout`. A node knows its
parent and the add message that puts it into its parent, and can answer what the designer needs about it: its label in
the tree, its path, which constraints its children have, which resize handles it offers and whether it accepts drops.

### Hierarchy
`Object`
`DdLayoutNode` (this is me)

### Instance Variables
- _parent_: `DdBoxNode` — the container, or nil for the root
- _addMessage_: `OCMessageNode` — the message that adds me to my parent, or nil for the root

### Public API
- `DdLayoutNode>>#path` — my indexes from the root
- `DdLayoutNode>>#nodeAtPath:` — a descendant by its path
- `DdLayoutNode>>#constraintPropertiesFor:` / `#constraintValuesOf:` — the constraints of a child
- `DdLayoutNode>>#treeLabel` / `#displayLabel` — what the component tree shows
"
Class {
	#name : 'DdLayoutNode',
	#superclass : 'Object',
	#instVars : [
		'parent',
		'addMessage'
	],
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'parsing' }
DdLayoutNode class >> blockMessagesOf: arg1 [

	| tmp1 tmp2 |
	(arg1 isBlock and: [ arg1 arguments size = 1 ]) ifFalse: [ ^ nil ].
	tmp1 := arg1 arguments first name.
	tmp2 := OrderedCollection new.
	arg1 body statements do: [ :arg2 |
			| tmp3 |
			tmp3 := arg2 isCascade
				        ifTrue: [ arg2 receiver ]
				        ifFalse: [ arg2 isMessage ifTrue: [ arg2 receiver ] ].
			(tmp3 notNil and: [ tmp3 isVariable and: [ tmp3 name = tmp1 ] ])
				ifFalse: [ ^ nil ].
			arg2 isCascade
				ifTrue: [ tmp2 addAll: arg2 messages ]
				ifFalse: [ tmp2 add: arg2 ] ].
	^ tmp2
]

{ #category : 'parsing' }
DdLayoutNode class >> blockSource: arg1 [

	^ OCParser parseExpression:
		  '[ :constraints | constraints ' , ('; ' join: arg1) , ' ]'
]

{ #category : 'parsing' }
DdLayoutNode class >> pointFromNode: arg1 [

	(arg1 notNil and: [ arg1 isMessage and: [ arg1 selector = #@ ] ])
		ifFalse: [ ^ nil ].
	(arg1 receiver isLiteralNode and: [
		 arg1 arguments first isLiteralNode ]) ifFalse: [ ^ nil ].
	^ arg1 receiver value @ arg1 arguments first value
]

{ #category : 'parsing' }
DdLayoutNode class >> pointFromText: aString [
	"'2 @ 1' or '2@1' (spacing depends on the formatter) -> 2@1, or nil when it is not a plain literal point."

	| cleaned parts |
	cleaned := aString select: [ :c |
		           c isDigit or: [ #( $@ $- ) includes: c ] ].
	parts := cleaned substrings: '@'.
	parts size = 2 ifFalse: [ ^ nil ].
	^ [ parts first asInteger @ parts second asInteger ]
		  on: Error
		  do: [ :error | nil ]
]

{ #category : 'parsing' }
DdLayoutNode class >> rectangleFromNode: anExpression [
"(10 @ 20 extent: 80 @ 30) or (10 @ 20 corner: 90 @ 50) written in the code -> a Rectangle,
or nil."

	| origin other |
	(anExpression notNil and: [
			 anExpression isMessage and: [
				 #( #extent: #corner: ) includes: anExpression selector ] ])
		ifFalse: [ ^ nil ].
	origin := self pointFromNode: anExpression receiver.
	other := self pointFromNode: anExpression arguments first.
	(origin isNil or: [ other isNil ]) ifTrue: [ ^ nil ].
	^ anExpression selector = #extent:
		  ifTrue: [ origin extent: other ]
		  ifFalse: [ origin corner: other ]
]

{ #category : 'testing' }
DdLayoutNode >> acceptsCellDrops [
"True for a container that is dropped into by cell (a grid) rather than by index among siblings."

	^ false
]

{ #category : 'testing' }
DdLayoutNode >> acceptsPointDrops [
"True for a container that is dropped into at a free pixel position (an absolute layout) rather
than by index among siblings or by grid cell."

	^ false
]

{ #category : 'accessing' }
DdLayoutNode >> addMessage [

	^ addMessage
]

{ #category : 'accessing' }
DdLayoutNode >> addMessage: aMessageNode [

	addMessage := aMessageNode
]

{ #category : 'constraints' }
DdLayoutNode >> addMessageFor: arg1 values: arg2 [

	^ self error: self kindLabel , ' has no constraints to set'
]

{ #category : 'accessing' }
DdLayoutNode >> addSelector [
	^ addMessage ifNotNil: [ :m | m selector ]
]

{ #category : 'enumerating' }
DdLayoutNode >> allNodesDo: aBlock [
	aBlock value: self.
	self children do: [ :each | each allNodesDo: aBlock ]
]

{ #category : 'testing' }
DdLayoutNode >> canDelete [
	^ parent notNil
]

{ #category : 'testing' }
DdLayoutNode >> canMoveDown [

	^ parent notNil and: [
			  parent childrenAreOrdered and: [
				  (parent children identityIndexOf: self) < parent children size ] ]
]

{ #category : 'testing' }
DdLayoutNode >> canMoveUp [

	^ parent notNil and: [
			  parent childrenAreOrdered and: [
				  (parent children identityIndexOf: self) > 1 ] ]
]

{ #category : 'resizing' }
DdLayoutNode >> childResizeHandles [

	^ #(  )
]

{ #category : 'accessing' }
DdLayoutNode >> children [

	^ #(  )
]

{ #category : 'testing' }
DdLayoutNode >> childrenAreOrdered [
"False when the position among siblings means nothing (a grid: the cell is the position)."

	^ true
]

{ #category : 'accessing' }
DdLayoutNode >> constraintArguments [ 
	^ addMessage
		  ifNil: [ #() ]
		  ifNotNil: [ :m |
			  (m arguments allButFirst collect: [ :each | each formattedCode ]) asArray ]
]

{ #category : 'constraints' }
DdLayoutNode >> constraintPropertiesFor: arg1 [

	^ #(  )
]

{ #category : 'constraints' }
DdLayoutNode >> constraintValuesOf: arg1 [

	^ Dictionary new
]

{ #category : 'labels' }
DdLayoutNode >> constraintsLabel [
"Everything the parent's add-message says about this node besides the node itself"

	| keywords |
	(addMessage isNil or: [ addMessage arguments size < 2 ]) ifTrue: [
		^ '' ].
	keywords := addMessage selector keywords allButFirst.
	^ (' ' join: (keywords
			    with: self constraintArguments
			    collect: [ :keyword :value | keyword , ' ' , value ]))
		  withSeparatorsCompacted
]

{ #category : 'searching' }
DdLayoutNode >> deepestContainerContaining: arg1 rectangles: arg2 [

	| tmp2 |
	tmp2 := nil.
	self allNodesDo: [ :arg3 |
			| tmp3 |
			arg3 isContainerNode ifTrue: [
					((tmp3 := arg2 value: arg3 path)
						 ifNil: [ false ]
						 ifNotNil: [ tmp3 containsPoint: arg1 ]) ifTrue: [
							(tmp2 isNil or: [ arg3 path size > tmp2 size ]) ifTrue: [
								tmp2 := arg3 path ] ] ] ].
	^ tmp2
]

{ #category : 'labels' }
DdLayoutNode >> displayLabel [
	"What the component tree shows. Defaults to the full label."

	^ self treeLabel
]

{ #category : 'properties' }
DdLayoutNode >> factoryValueFor: aProperty [
"A property given to the factory instead of the cascade (SpFrameLayout newLabel: 'x'), or nil."

	^ nil
]

{ #category : 'searching' }
DdLayoutNode >> findWidgetNamed: aString [
	"The widget node whose variable is aString (a String or a Symbol), or nil."

	self allNodesDo: [ :node |
			(node isWidgetNode and: [ node varName asString = aString asString ])
				ifTrue: [ ^ node ] ].
	^ nil
]

{ #category : 'grid' }
DdLayoutNode >> gridConstraintFromBlock: aSelector [
"For a child added with add:withConstraints: [ :c | c position: 2 @ 1; span: 1 @ 2 ]: the point
given to aSelector in the block, or nil."

	addMessage arguments size = 2 ifFalse: [ ^ nil ].
	(self class blockMessagesOf: addMessage arguments second) ifNotNil: [
			:messages |
			messages do: [ :each |
					each selector = aSelector ifTrue: [
						^ self class pointFromNode: each arguments first ] ] ].
	^ nil
]

{ #category : 'grid' }
DdLayoutNode >> gridPosition [
"The cell (column@row) this node has in a grid, or nil when it is not a grid child."

	| arguments |
	addMessage ifNil: [ ^ nil ].
	addMessage selector = #add:withConstraints: ifTrue: [
		^ self gridConstraintFromBlock: #position: ].
	arguments := self constraintArguments.
	arguments isEmpty ifTrue: [ ^ nil ].
	^ self class pointFromText: arguments first
]

{ #category : 'grid' }
DdLayoutNode >> gridSpan [
"How many columns@rows this node covers in a grid: 1@1 unless it says otherwise."

	| arguments |
	(addMessage notNil and: [
		 addMessage selector = #add:withConstraints: ]) ifTrue: [
		^ (self gridConstraintFromBlock: #span:) ifNil: [ 1 @ 1 ] ].
	arguments := self constraintArguments.
	arguments size >= 2 ifFalse: [ ^ 1 @ 1 ].
	^ (self class pointFromText: arguments second) ifNil: [ 1 @ 1 ]
]

{ #category : 'testing' }
DdLayoutNode >> isContainerNode [

	^ false
]

{ #category : 'testing' }
DdLayoutNode >> isDescendantOf: aNode [
	| current |
	current := parent.
	[ current notNil ] whileTrue: [
			current == aNode ifTrue: [ ^ true ].
			current := current parent ].
	^ false
]

{ #category : 'testing' }
DdLayoutNode >> isWidgetNode [
	^ false
]

{ #category : 'labels' }
DdLayoutNode >> labelForMessage: aMessage [
"'spacing: 10' for a keyword message, 'vAlignStart' for a unary one"

	aMessage arguments isEmpty ifTrue: [ ^ aMessage selector asString ].
	^ (' ' join: (aMessage selector keywords
			    with:
			    (aMessage arguments collect: [ :each | each formattedCode ])
			    collect: [ :keyword :value | keyword , ' ' , value ]))
		  withSeparatorsCompacted
]

{ #category : 'properties' }
DdLayoutNode >> layoutProperties [

	^ #(  )
]

{ #category : 'navigation' }
DdLayoutNode >> nodeAtPath: arg1 [

	^ arg1 inject: self into: [ :arg2 :arg3 | arg2 children at: arg3 ]
]

{ #category : 'accessing' }
DdLayoutNode >> parent [
	^ parent
]

{ #category : 'accessing' }
DdLayoutNode >> parent: aNode [
	parent := aNode
]

{ #category : 'navigation' }
DdLayoutNode >> path [
	"Indexes of this node from the root, e.g. #(3 2). The root itself has an empty path."

	parent ifNil: [ ^ #(  ) ].
	^ parent path , { (parent children identityIndexOf: self) }
]

{ #category : 'printing' }
DdLayoutNode >> printTreeOn: aStream indent: n [
	aStream
		next: n * 2 put: $ ;
		print: self;
		cr.
	self children do: [ :c | c printTreeOn: aStream indent: n + 1 ]
]

{ #category : 'editing' }
DdLayoutNode >> replaceAddMessageWith: arg1 [

	| tmp1 |
	tmp1 := parent cascade messages identityIndexOf: addMessage.
	tmp1 = 0 ifTrue: [
		^ self error: 'Add-message not found in parent cascade' ].
	nil.
	arg1
		receiver: parent cascade receiver copy;
		parent: parent cascade.
	parent cascade messages at: tmp1 put: arg1.
	addMessage := arg1
]

{ #category : 'resizing' }
DdLayoutNode >> resizeHandles [

	| tmp1 |
	^ (tmp1 := parent)
		  ifNil: [ #(  ) ]
		  ifNotNil: [ tmp1 resizeHandlesFor: self ]
]

{ #category : 'resizing' }
DdLayoutNode >> resizeHandlesFor: arg1 [

	^ self childResizeHandles
]

{ #category : 'labels' }
DdLayoutNode >> treeLabel [
	^ self printString
]

{ #category : 'printing' }
DdLayoutNode >> treeString [
	^ String streamContents: [ :s | self printTreeOn: s indent: 0 ]
]

{ #category : 'accessing' }
DdLayoutNode >> widgetNames [
	^ #(  )
]
