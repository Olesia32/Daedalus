"
I am the Layout tab of the property panel. For the selected node I show the properties of its own layout, when it is a
container, and its constraints in the parent; Apply writes the changed values through `DdLayoutEditor` and recompiles the
class. Related inputs are coupled, e.g. a box child's expand with its size.

### Hierarchy
`SpPresenter`
`DdLayoutPropertiesPresenter` (this is me)

### Instance Variables
- _presenterClass_: `Class` — the class being designed
- _path_: `Array` — the path of the selected node
- _kindLabel_: `SpLabelPresenter` — the kind of the node
- _rows_: `Dictionary` — layout property -> its input
- _constraintRows_: `Dictionary` — constraint key -> its input
- _notebook_: `SpNotebookPresenter` — the sections, when shown in a window
- _applyButton_: `SpButtonPresenter` — writes the changes
- _applyAction_: `BlockClosure` — called after the changes were applied

### Public API
- `DdLayoutPropertiesPresenter class>>#embeddedForClass:path:` — the tab for a node, to embed in the panel
"
Class {
	#name : 'DdLayoutPropertiesPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'presenterClass',
		'path',
		'kindLabel',
		'rows',
		'notebook',
		'applyButton',
		'applyAction',
		'constraintRows',
		'embeddedMode',
		'initialValues',
		'gridHeightInput',
		'sizeParentKind',
		'sizeVarName'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'instance creation' }
DdLayoutPropertiesPresenter class >> embeddedForClass: arg1 path: arg2 [

	| tmp1 |
	tmp1 := self new.
	tmp1 setClass: arg1 path: arg2 embedded: true.
	^ tmp1 yourself
]

{ #category : 'instance creation' }
DdLayoutPropertiesPresenter class >> forClass: arg1 path: arg2 [

	| tmp1 |
	tmp1 := self new.
	tmp1 setClass: arg1 path: arg2 embedded: false.
	^ tmp1 yourself
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> addOwnSectionFor: aNode editor: anEditor to: aBox [

	kindLabel := self newLabel
		             label: aNode kindLabel;
		             yourself.
	aBox add: kindLabel expand: false.
	aNode layoutProperties isEmpty ifTrue: [
			^ aBox
				  add: (self newLabel
						   label: 'This layout has no properties of its own.';
						   yourself)
				  expand: false ].
	aNode layoutProperties do: [ :property |
			| input |
			input := self
				         newInputFor: property
				         value: (anEditor valueOf: property at: path).
			rows add: property -> input.
			aBox add: (self rowFor: property with: input) expand: false ].
	self coupleExpandingColumns
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> addParentSectionFor: aNode in: aContainer editor: anEditor to: aBox [
	"As before. For a selected widget, a style width:/height: already in the code fills the size
	field when the container has none: in a box the size along it (unless the widget expands), in an
	absolute layout the extent when both are there."

	| properties values styleWidth styleHeight |
	properties := aContainer constraintPropertiesFor: aNode.
	properties isEmpty ifTrue: [ ^ self ].
	aBox
		add: (self newLabel
				 label: 'In ' , aContainer kindLabel;
				 yourself)
		expand: false.
	values := anEditor constraintValuesAt: path.
	values ifNil: [
		^ aBox
			  add: (self newLabel
					   label: 'Written in a form the designer cannot edit - change it in the code.';
					   yourself)
			  expand: false ].
	values := values copy.
	sizeVarName ifNotNil: [
		styleWidth := self styleSize: #width:.
		styleHeight := self styleSize: #height:.
		aContainer class == DdBoxNode ifTrue: [
			((values at: aContainer sizeKey ifAbsent: [ nil ]) isNil and: [
				 (values at: #expand ifAbsent: [ true ]) == false ]) ifTrue: [
				(aContainer isHorizontal ifTrue: [ styleWidth ] ifFalse: [ styleHeight ]) ifNotNil: [ :size |
					values at: aContainer sizeKey put: size ] ] ].
		((aContainer isKindOf: DdAbsoluteNode) and: [
			 (values at: #extent ifAbsent: [ nil ]) isNil and: [ styleWidth notNil and: [ styleHeight notNil ] ] ])
			ifTrue: [ values at: #extent put: styleWidth @ styleHeight ] ].
	properties do: [ :property |
		| input |
		input := self
			         newConstraintInputFor: property
			         value: (values at: property key ifAbsent: [ property default ]).
		constraintRows add: property -> input.
		aBox add: (self rowFor: property with: input) expand: false ].
	self coupleExpandWithSizeIn: aBox

]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> addSizeSectionFor: aNode in: aContainer to: aBox [
	"What can be said about the size of a widget in aContainer, beyond its constraints."

	| note |
	aContainer class == DdBoxNode ifTrue: [
		note := (aContainer isHorizontal ifTrue: [ 'Height' ] ifFalse: [ 'Width' ])
			        , ': the box stretches it' ].
	(aContainer isKindOf: DdGridNode) ifTrue: [
		self isStyleableVar
			ifTrue: [
				gridHeightInput := self newTextInput
					                   text: ((self styleSize: #height:) ifNil: [ '' ] ifNotNil: [ :size | size printString ]);
					                   placeholder: 'natural';
					                   yourself.
				aBox add: (SpBoxLayout newLeftToRight
						 spacing: 4;
						 add: (self newLabel label: 'Height'; yourself) width: 120;
						 add: gridHeightInput;
						 yourself) expand: false.
				note := 'Width: set by the column' ]
			ifFalse: [ note := 'Height: Make styleable first' ] ].
	(aContainer isKindOf: DdPanedNode) ifTrue: [ note := 'Size: set by the slider' ].
	((aContainer isKindOf: DdScrollNode) or: [
		 (aContainer isKindOf: DdOverlayNode) or: [ aContainer isKindOf: DdFrameNode ] ]) ifTrue: [
		note := 'Size: set by the ' , aContainer kindLabel asLowercase ].
	note ifNotNil: [ aBox add: (self newLabel label: note; yourself) expand: false ]

]

{ #category : 'actions' }
DdLayoutPropertiesPresenter >> apply [
	"Writes both sections (and, for a widget, its size) at once, so one Apply is one undo step."

	| editor |
	[
	editor := DdLayoutEditor forClass: presenterClass.
	rows do: [ :row | editor set: row key to: (self valueOf: row value for: row key) at: path ].
	constraintRows isEmpty ifFalse: [
		| values |
		values := Dictionary new.
		constraintRows do: [ :row |
			values at: row key key put: (self constraintValueOf: row value for: row key) ].
		editor setConstraints: values at: path ].
	editor applyTo: presenterClass.
	self applyStyleSize ]
		on: Error
		do: [ :error | ^ self inform: error messageText ].
	initialValues := self currentValues.
	applyAction ifNotNil: [ :action | action value: editor ]

]

{ #category : 'size' }
DdLayoutPropertiesPresenter >> applyStyleSize [
	"In a box or an absolute layout the size is the container's: style width:/height: lines of the
	widget have no effect and are removed. In a grid the Height field is the style height: (written,
	or removed when empty), and a style width: is removed."

	| source ast toRemove assignment height newSource |
	sizeVarName ifNil: [ ^ self ].
	sizeParentKind ifNil: [ ^ self ].
	((sizeParentKind includesBehavior: DdBoxNode) and: [
		 sizeParentKind == DdBoxNode or: [ (sizeParentKind includesBehavior: DdAbsoluteNode) or: [ sizeParentKind includesBehavior: DdGridNode ] ] ]) ifFalse: [ ^ self ].
	source := self initializePresentersSource.
	source ifNil: [ ^ self ].
	ast := OCParser parseMethod: source.
	toRemove := ast body statements select: [ :each |
		            each isMessage and: [
			            each receiver isVariable and: [
				            each receiver name = sizeVarName and: [
					            (sizeParentKind includesBehavior: DdGridNode)
						            ifTrue: [ each selector = #width: or: [ gridHeightInput notNil and: [ each selector = #height: ] ] ]
						            ifFalse: [ #( #width: #height: ) includes: each selector ] ] ] ] ].
	toRemove do: [ :each | ast body removeNode: each ].
	((sizeParentKind includesBehavior: DdGridNode) and: [ gridHeightInput notNil ]) ifTrue: [
		gridHeightInput text asString trimBoth ifNotEmpty: [ :text |
			height := Number readFrom: text ifFail: [ ^ self error: 'Height: "' , text , '" is not a number' ].
			assignment := ast body statements
				              detect: [ :each | each isAssignment and: [ each variable name = sizeVarName ] ]
				              ifNone: [ nil ].
			assignment ifNotNil: [
				ast body
					addNode: (OCParser parseExpression: sizeVarName , ' height: ' , height printString)
					after: assignment ] ] ].
	newSource := ast formattedCode.
	(toRemove isEmpty and: [ height isNil ]) ifTrue: [ ^ self ].
	presenterClass compile: newSource

]

{ #category : 'accessing' }
DdLayoutPropertiesPresenter >> constraintInputFor: arg1 [

	^ (constraintRows detect: [ :arg2 | arg2 key key = arg1 ]) value
]

{ #category : 'private' }
DdLayoutPropertiesPresenter >> constraintValueOf: arg1 for: arg2 [

	| tmp1 tmp2 tmp3 |
	arg2 kind = #boolean ifTrue: [ ^ arg1 state ].
	nil.
	arg2 kind = #choice ifTrue: [ ^ arg1 selectedItem ].
	nil.
	tmp1 := arg1 text asString trimBoth.
	tmp1 isEmpty ifTrue: [ ^ arg2 default ].
	nil.
	arg2 kind = #number ifTrue: [
			tmp3 := Number readFrom: tmp1 ifFail: [ ].
			^ tmp3
				  ifNil: [
				  self error: arg2 label , ': "' , tmp1 , '" is not a number' ]
				  ifNotNil: [ tmp3 ] ].
	nil.
	tmp2 := [
	        DdLayoutNode pointFromNode: (OCParser parseExpression: tmp1) ]
		        on: Error
		        do: [ ].
	^ tmp2
		  ifNil: [
		  self error: arg2 label , ': write it as x@y, for example 2@1' ]
		  ifNotNil: [ tmp2 ]
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> coupleExpandWithSizeIn: aBox [

	| expandRow sizeRow fillRow expandInput |
	expandRow := constraintRows
		             detect: [ :each | each key key = #expand ]
		             ifNone: [ ^ self ].
	expandInput := expandRow value.
	fillRow := constraintRows
		           detect: [ :each | each key key = #fill ]
		           ifNone: [ nil ].
	fillRow ifNotNil: [
			fillRow value enabled: expandInput state.
			expandInput whenChangedDo: [ :checked |
				fillRow value enabled: checked ] ].
	sizeRow := constraintRows
		           detect: [ :each |
		           #( #width #height ) includes: each key key ]
		           ifNone: [ ^ self ].
	expandInput whenChangedDo: [ :checked |
		checked ifTrue: [ sizeRow value text: '' ] ].
	sizeRow value whenTextChangedDo: [ :text |
		text asString trimBoth isEmpty ifFalse: [ expandInput state: false ] ].
	aBox
		add: (self newLabel
				 label:
					 'A fixed ' , sizeRow key label asLowercase
					 , ' turns Expand off.';
				 yourself)
		expand: false
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> coupleExpandingColumns [
"An expanding column does nothing while all columns have the same width: typing column
numbers unchecks 'Same width for all columns'."

	| columns sameWidth |
	columns := rows
		           detect: [ :each | each key selector = #column:expand: ]
		           ifNone: [ ^ self ].
	sameWidth := rows
		             detect: [ :each |
		             each key selector = #beColumnHomogeneous ]
		             ifNone: [ ^ self ].
	columns value whenTextChangedDo: [ :text |
			text asString trimBoth isEmpty ifFalse: [
				sameWidth value state: false ] ]
]

{ #category : 'testing' }
DdLayoutPropertiesPresenter >> currentValues [
	"What the inputs show now, to tell whether anything was changed."

	^ (rows collect: [ :row | [ self valueOf: row value for: row key ] on: Error do: [ #invalid ] ]) asArray
	  , (constraintRows collect: [ :row | [ self constraintValueOf: row value for: row key ] on: Error do: [ #invalid ] ]) asArray
	  , { gridHeightInput ifNotNil: [ :input | input text asString trimBoth ] }

]

{ #category : 'testing' }
DdLayoutPropertiesPresenter >> hasChanges [
	^ self currentValues ~= initialValues

]

{ #category : 'size' }
DdLayoutPropertiesPresenter >> initializePresentersSource [
	^ presenterClass sourceCodeAt: #initializePresenters ifAbsent: [ nil ]

]

{ #category : 'accessing' }
DdLayoutPropertiesPresenter >> inputFor: arg1 [

	^ (rows detect: [ :arg2 | arg2 key selector = arg1 ]) value
]

{ #category : 'size' }
DdLayoutPropertiesPresenter >> isStyleableVar [
	"Whether the widget can take a style height: it is wrapped by PresenterDecorator or is a library
	component (a BasePresenter)."

	| source ast assignment expression receiverClass |
	source := self initializePresentersSource.
	source ifNil: [ ^ false ].
	ast := [ OCParser parseMethod: source ] on: Error do: [ ^ false ].
	assignment := ast body statements
		              detect: [ :each | each isAssignment and: [ each variable name = sizeVarName ] ]
		              ifNone: [ ^ false ].
	expression := assignment value.
	expression isMessage ifFalse: [ ^ false ].
	(expression receiver isVariable and: [ expression receiver name = 'PresenterDecorator' ]) ifTrue: [ ^ true ].
	(expression receiver isVariable and: [ expression selector = #new ]) ifFalse: [ ^ false ].
	receiverClass := Smalltalk globals at: expression receiver name asSymbol ifAbsent: [ ^ false ].
	^ receiverClass isClass and: [ receiverClass inheritsFrom: BasePresenter ]

]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> newConstraintInputFor: arg1 value: arg2 [

	| tmp1 tmp2 tmp3 tmp4 |
	arg1 kind = #boolean ifTrue: [
			tmp3 := self newCheckBox.
			tmp3
				label: arg1 label;
				state: arg2 == true.
			^ tmp3 yourself ].
	nil.
	arg1 kind = #choice ifTrue: [
			tmp4 := self newDropList.
			tmp4
				items: arg1 choices;
				display: [ :arg3 | arg3 asString ];
				selectItem: arg2.
			^ tmp4 yourself ].
	nil.
	tmp2 := self newTextInput.
	tmp2
		text: (arg2 ifNil: [ '' ] ifNotNil: [ arg2 printString ]);
		placeholder: ((tmp1 := arg1 default)
				 ifNil: [ 'natural' ]
				 ifNotNil: [ tmp1 printString ]).
	^ tmp2 yourself
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> newInputFor: aProperty value: aValue [

	aProperty isFlag ifTrue: [
			^ self newCheckBox
				  label: aProperty label;
				  state: aValue == true;
				  yourself ].
	aProperty isAlign ifTrue: [
			^ self newDropList
				  items: aProperty choices;
				  display: [ :each | each asString ];
				  selectItem: aValue;
				  yourself ].
	aProperty isIndexList ifTrue: [
			^ self newTextInput
				  text: (', ' join:
							   ((aValue ifNil: [ #(  ) ]) collect: [ :each |
									    each printString ]));
				  placeholder: 'none, e.g. 2, 3';
				  yourself ].
	aProperty isString ifTrue: [
			^ self newTextInput
				  text: (aValue ifNil: [ '' ]);
				  placeholder: 'none';
				  yourself ].
	^ self newTextInput
		  text: (aValue ifNil: [ '' ] ifNotNil: [ aValue printString ]);
		  placeholder: 'default';
		  yourself
]

{ #category : 'accessing' }
DdLayoutPropertiesPresenter >> path [

	^ path
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> rowFor: arg1 with: arg2 [

	| tmp1 tmp2 |
	(arg2 isKindOf: SpCheckBoxPresenter) ifTrue: [ ^ arg2 ].
	nil.
	tmp1 := SpBoxLayout newLeftToRight.
	tmp1 spacing: 4.
	tmp2 := self newLabel.
	tmp2 label: arg1 label.
	tmp1
		add: tmp2 yourself width: 120;
		add: arg2.
	^ tmp1 yourself
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> setClass: arg1 path: arg2 [

	self setClass: arg1 path: arg2 embedded: false
]

{ #category : 'initialization' }
DdLayoutPropertiesPresenter >> setClass: aClass path: aPath embedded: aBoolean [
	"Two sections: the layout's own properties (only for a container), then how the node sits in
	its parent (for anything but the root). Embedded (the Layout tab of a selected widget) it also has
	the widget's size and no Apply of its own: the property panel's Apply writes it."

	| editor node box content |
	presenterClass := aClass.
	path := aPath.
	embeddedMode := aBoolean.
	editor := DdLayoutEditor forClass: aClass.
	node := editor nodeAt: aPath.
	rows := OrderedCollection new.
	constraintRows := OrderedCollection new.
	gridHeightInput := nil.
	sizeVarName := (aBoolean and: [ node isWidgetNode ]) ifTrue: [ node varName asString ].
	sizeParentKind := node parent ifNotNil: [ :parent | parent class ].
	box := SpBoxLayout newTopToBottom
		       spacing: 6;
		       yourself.
	node isContainerNode ifTrue: [ self addOwnSectionFor: node editor: editor to: box ].
	node parent ifNotNil: [ :container |
		self addParentSectionFor: node in: container editor: editor to: box.
		sizeVarName ifNotNil: [ self addSizeSectionFor: node in: container to: box ] ].
	(rows isEmpty and: [ constraintRows isEmpty and: [ gridHeightInput isNil ] ]) ifTrue: [
		box add: (self newLabel label: 'Nothing to set here.'; yourself) expand: false ].
	applyButton := self newButton
		               label: 'Apply';
		               action: [ self apply ];
		               enabled: (rows notEmpty or: [ constraintRows notEmpty ]);
		               yourself.
	initialValues := self currentValues.
	aBoolean ifTrue: [ ^ self layout: box ].
	content := SpPresenter new.
	content layout: box.
	notebook := self newNotebook.
	notebook addPage: (SpNotebookPage title: 'Layout' provider: [ content ]).
	self layout: (SpBoxLayout newTopToBottom
			 add: notebook;
			 add: applyButton expand: false;
			 yourself)

]

{ #category : 'size' }
DdLayoutPropertiesPresenter >> styleSize: aSelector [
	"The number in 'sizeVarName width: 120' (or height:) in initializePresenters, or nil."

	| source ast statement |
	sizeVarName ifNil: [ ^ nil ].
	source := self initializePresentersSource.
	source ifNil: [ ^ nil ].
	ast := [ OCParser parseMethod: source ] on: Error do: [ ^ nil ].
	statement := ast body statements
		             detect: [ :each |
			             each isMessage and: [
				             each receiver isVariable and: [
					             each receiver name = sizeVarName and: [ each selector = aSelector ] ] ] ]
		             ifNone: [ ^ nil ].
	^ statement arguments first isLiteralNode
		  ifTrue: [
			  statement arguments first value isNumber
				  ifTrue: [ statement arguments first value ]
				  ifFalse: [ nil ] ]
		  ifFalse: [ nil ]

]

{ #category : 'private' }
DdLayoutPropertiesPresenter >> valueOf: anInput for: aProperty [

	| text number |
	aProperty isFlag ifTrue: [ ^ anInput state ].
	aProperty isAlign ifTrue: [ ^ anInput selectedItem ].
	aProperty isString ifTrue: [
			text := anInput text asString.
			^ text isEmpty
				  ifTrue: [ nil ]
				  ifFalse: [ text ] ].
	text := anInput text asString trimBoth.
	aProperty isIndexList ifTrue: [
			^ ((text substrings: ', ') collect: [ :each |
					   (Number readFrom: each ifFail: [ nil ]) ifNil: [
						   ^ self error:
							     aProperty label , ': "' , each , '" is not a number' ] ])
				  asArray ].
	text isEmpty ifTrue: [ ^ nil ].
	number := Number readFrom: text ifFail: [ nil ].
	number ifNil: [
		^ self error: aProperty label , ': "' , text , '" is not a number' ].
	^ number
]

{ #category : 'accessing' }
DdLayoutPropertiesPresenter >> whenAppliedDo: arg1 [

	applyAction := arg1
]
