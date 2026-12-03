"
I am a service object responsible for adding a new widget to an edited presenter class. I modify the class programmatically: I add
an instance variable, patch `initializePresenters` to initialize it, and patch `defaultLayout` to include it in the layout cascade.

### Hierarchy
`Object`
`DdAddWidgetService` (this is me)

### Instance Variables
- _presenterClass_: a `Class` — the `SpPresenter` subclass currently
  being edited in the designer
"
Class {
	#name : 'DdAddWidgetService',
	#superclass : 'Object',
	#instVars : [
		'presenterClass'
	],
	#category : 'Daedalus-Daedalus-Services',
	#package : 'Daedalus',
	#tag : 'Daedalus-Services'
}

{ #category : 'accessing' }
DdAddWidgetService >> addInstVar: varName [
	"Add varName as an instance variable via RBAddInstanceVariableRefactoring, skipping the operation silently if the variable already exists."

	(presenterClass instVarNames includes: varName) ifTrue: [ ^ self ].
	(RBAddInstanceVariableRefactoring
		 variable: varName
		 class: presenterClass) execute
]

{ #category : 'accessing' }
DdAddWidgetService >> addVariableFor: arg1 [

	| tmp1 |
	tmp1 := self generateVarNameFor: arg1.
	self
		addInstVar: tmp1;
		patchInitializePresenters: tmp1 initExpression: arg1 initExpression.
	^ tmp1
]

{ #category : 'accessing' }
DdAddWidgetService >> addWidget: aDescriptor [
  "The main entry point for adding a widget. I derive a unique variable name from aDescriptor, register it as an instance variable,
patch both initializePresenters and defaultLayout, and return the generated name."
	| varName |
	varName := self generateVarNameFor: aDescriptor.
	self addInstVar: varName.
	self
		patchInitializePresenters: varName
		initExpression: aDescriptor initExpression.
	self patchDefaultLayout: varName.
	^ varName
]

{ #category : 'accessing' }
DdAddWidgetService >> generateVarNameFor: aDescriptor [
	"Derive a collision-free variable name from aDescriptor's label by lowercasing it and appending an integer suffix until the name
is unique among all existing instance variable names."

	| base cleaned existing index |
	base := aDescriptor label asLowercase copyReplaceAll: ' ' with: ''.
	cleaned := base select: [ :ch | ch isLetter or: [ ch isDigit ] ].
	cleaned isEmpty ifTrue: [ cleaned := 'widget' ].
	cleaned first isDigit ifTrue: [ cleaned := 'widget' , cleaned ].

	existing := presenterClass allInstVarNames.
	index := 1.

	[ existing includes: cleaned , index printString ] whileTrue: [
		index := index + 1 ].

	^ cleaned , index printString
]

{ #category : 'accessing' }
DdAddWidgetService >> patchDefaultLayout: varName [
	"Adds varName at the end of the root layout. The layout is edited through DdLayoutEditor, so any
	form of defaultLayout it reads is fine; a grid or an absolute root gets the widget at its own place."

	| editor root |
	(presenterClass includesSelector: #defaultLayout) ifFalse: [ ^ self ].
	editor := DdLayoutEditor forClass: presenterClass.
	root := editor root.
	(root isNil or: [ root isContainerNode not ]) ifTrue: [ ^ self ].
	(root isKindOf: DdGridNode)
		ifTrue: [
			editor
				insertGridWidget: varName
				into: #(  )
				atPosition: 1 @ (root children size + 1)
				span: nil ]
		ifFalse: [
			(root isKindOf: DdAbsoluteNode)
				ifTrue: [ editor insertAbsoluteWidget: varName into: #(  ) atPoint: 10 @ 10 extent: nil ]
				ifFalse: [ editor insertWidget: varName into: #(  ) at: root children size + 1 ] ].
	editor applyTo: presenterClass

]

{ #category : 'accessing' }
DdAddWidgetService >> patchInitializePresenters: varName initExpression: anExpr [
	"Adds 'varName := anExpr' at the end of initializePresenters (before a final return, if any), so the
	widgets come in the order they were added. A missing method is created with the super call."

	| source ast newNode statements |
	source := presenterClass sourceCodeAt: #initializePresenters ifAbsent: [ nil ].
	source ifNil: [
		presenterClass
			compile: 'initializePresenters' , String cr , String cr , String tab , 'super initializePresenters.'
				, String cr , String tab , varName , ' := ' , anExpr
			classified: 'initialization'.
		^ self ].
	ast := OCParser parseMethod: source.
	newNode := OCParser parseExpression: varName , ' := ' , anExpr.
	statements := ast body statements.
	(statements notEmpty and: [ statements last isReturn ])
		ifTrue: [ ast body addNode: newNode before: statements last ]
		ifFalse: [ ast body addNode: newNode ].
	presenterClass compile: ast formattedCode

]

{ #category : 'accessing' }
DdAddWidgetService >> presenterClass: aClass [ 
    presenterClass := aClass
]
