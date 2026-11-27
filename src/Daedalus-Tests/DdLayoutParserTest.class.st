Class {
	#name : 'DdLayoutParserTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests - absolute' }
DdLayoutParserTest >> testAbsoluteNestedInsideBox [
	| e |
	e := DdLayoutEditor on: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: (DdAbsoluteLayout new add: b atPoint: 10 @ 10; yourself);
		  yourself'.
	self assert: (e root children at: 2) class equals: DdAbsoluteNode.
	self assert: (e root children at: 2) children first varName equals: 'b'

]

{ #category : 'tests' }
DdLayoutParserTest >> testAddLastIsAChild [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newLeftToRight
		add: statusLabel;
		addLast: okButton expand: false;
		addLast: cancelButton;
		yourself'.
	self assert: root children size equals: 3.
	self assert: root propertyMessages isEmpty.
	self assert: root children last varName asString equals: 'cancelButton'

]

{ #category : 'tests - absolute' }
DdLayoutParserTest >> testEmptyAbsoluteTemplateParses [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ ' , (DdLayoutEditor sourceForContainerKind: #absolute).
	self assert: root class equals: DdAbsoluteNode.
	self assert: root children isEmpty

]

{ #category : 'tests - grid' }
DdLayoutParserTest >> testEmptyGridTemplateParses [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ ' , (DdLayoutEditor sourceForContainerKind: #grid).
	self assert: root class equals: DdGridNode.
	self assert: root children isEmpty

]

{ #category : 'tests' }
DdLayoutParserTest >> testEveryPresenterInImageParsesAndLabels [
	"Every defaultLayout of the image is read without an error, and every node can name itself in
	the component tree: what the parser does not understand becomes an opaque node, never an error."
	| failures |
	failures := OrderedCollection new.
	SpPresenter allSubclasses do: [ :aClass |
		(aClass includesSelector: #defaultLayout) ifTrue: [
			[
			(DdLayoutParser new parseMethodSource: (aClass >> #defaultLayout) sourceCode)
				ifNotNil: [ :root | root allNodesDo: [ :node | node treeLabel ] ] ]
				on: Error
				do: [ :error | failures add: aClass name -> error messageText ] ] ].
	self assert: failures isEmpty description: failures printString

]

{ #category : 'tests' }
DdLayoutParserTest >> testLiteralChildIsOpaque [

	| tree |
	tree := DdLayoutParser new parseMethodSource:
		        'defaultLayout
		^ SpBoxLayout newTopToBottom
		  add: ''Title'' expand: false;
		yourself'.
	self assert: tree children first class equals: DdOpaqueNode

]

{ #category : 'tests' }
DdLayoutParserTest >> testNestedBox [

	| tree inner |
	tree := DdLayoutParser new parseMethodSource:
		        'defaultLayout
		^ SpBoxLayout newTopToBottom
		add: (SpBoxLayout newLeftToRight
		add: p width: 150;
		add: w;
		yourself);
		add: c height: 150;
		yourself'.
	self assert: tree children size equals: 2.
	inner := tree children first.
	self assert: inner class equals: DdBoxNode.
	self assert: inner children size equals: 2.
	self assert: inner parent == tree.
	self assert: inner children first varName equals: 'p'

]

{ #category : 'tests - scroll and overlay' }
DdLayoutParserTest >> testOverlayIsParsedWithMainChildAndOverlays [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpOverlayLayout new
		child: a;
		addOverlay: b;
		addOverlay: c withConstraints: [ :constraints | constraints vAlignEnd ];
		yourself'.
	self assert: root class equals: DdOverlayNode.
	self assert: (root children collect: [ :each | each varName asString ]) asArray
		equals: #( 'a' 'b' 'c' ).
	self assert: root propertyMessages isEmpty

]

{ #category : 'tests - paned' }
DdLayoutParserTest >> testPanedFirstSecondFollowsPositionsNotMessageOrder [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpPanedLayout newLeftToRight
		positionOfSlider: 0.3;
		second: b;
		first: a;
		yourself'.
	self assert: root class equals: DdPanedNode.
	self assert: (root children collect: [ :each | each varName asString ]) asArray equals: #( 'a' 'b' ).
	self assert: (root propertyMessages collect: [ :each | each selector ]) asArray
		equals: #( #positionOfSlider: )

]

{ #category : 'tests - paned' }
DdLayoutParserTest >> testPanedMixingFirstWithAddStaysOpaque [
	self
		assert: (DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpPanedLayout newLeftToRight add: a; second: b; yourself') class
		equals: DdOpaqueNode

]

{ #category : 'tests - scroll and overlay' }
DdLayoutParserTest >> testParseExpressionSource [
	"Empty scroll and overlay templates parse."
	#( #scroll #overlay ) do: [ :kind |
		| node |
		node := DdLayoutParser new parseExpressionSource:
			(DdLayoutEditor sourceForContainerKind: kind).
		self assert: node isContainerNode.
		self assert: node children isEmpty.
		self assert: node propertyMessages isEmpty ]

]

{ #category : 'tests' }
DdLayoutParserTest >> testParseMethodSource [
	"Flat box."
	| tree |
	tree := DdLayoutParser new parseMethodSource:
		        'defaultLayout
	  	^ SpBoxLayout newTopToBottom
		  spacing: 10;
		  add: a expand: false;
		  add: b;
		  yourself'.
	self assert: tree class equals: DdBoxNode.
	self assert: tree factorySelector equals: #newTopToBottom.
	self
		assert: (tree propertyMessages collect: #selector) asArray
		equals: #( #spacing: ).
	self assert: tree children size equals: 2.
	self assert: tree children first varName equals: 'a'.
	self assert: tree children first addSelector equals: #add:expand:.
	self
		assert: tree children first constraintArguments
		equals: #( 'false' ).
	self assert: tree children second constraintArguments isEmpty

]

{ #category : 'tests - absolute' }
DdLayoutParserTest >> testParsesAbsoluteLayout [
	| e |
	e := DdLayoutEditor on: self absoluteFormFixture.
	self assert: e root class equals: DdAbsoluteNode.
	self assert: e root treeLabel equals: 'Absolute'.
	self assert: e root children size equals: 3.
	self assert: e root children first treeLabel equals: 'nameLabel [atPoint: 20 @ 20 extent: 80 @ 25]'.
	self assert: e root children second treeLabel equals: 'nameField [atPoint: 110 @ 20]'.
	self assert: e root children third treeLabel equals: 'okButton [bounds: (110 @ 60 corner: 190 @ 90)]'

]

{ #category : 'tests - grid' }
DdLayoutParserTest >> testParsesDeprecatedGridSyntax [
	| e |
	e := DdLayoutEditor on: self deprecatedGridFormFixture.
	self assert: e root class equals: DdGridNode.
	self assert: e root children size equals: 2.
	self assert: e root children first treeLabel equals: 'nameLabel [at: 1 @ 1]'.
	self assert: e root children second treeLabel equals: 'nameField [at: 2 @ 1 span: 1 @ 1]'

]

{ #category : 'tests - grid' }
DdLayoutParserTest >> testParsesModernGridSyntax [
	| e |
	e := DdLayoutEditor on: self gridFormFixture.
	self assert: e root class equals: DdGridNode.
	self assert: e root treeLabel equals: 'Grid (columnSpacing: 4)'.
	self assert: e root children size equals: 3.
	self assert: e root children first treeLabel equals: 'nameLabel [atPoint: 1 @ 1]'.
	self assert: e root children third treeLabel equals: 'buttons [atPoint: 1 @ 2 span: 2 @ 1]'

]

{ #category : 'tests - paned' }
DdLayoutParserTest >> testParsesPaned [
	| e |
	e := DdLayoutEditor on: self panedFixture.
	self assert: e root children first class equals: DdPanedNode.
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom'. '  Paned #newLeftToRight positionOfSlider:'.
			'    a #add: #()'. '    b #add: #()'. '  c #add:expand: #(''false'')' }

]

{ #category : 'tests - absolute' }
DdLayoutParserTest >> testPlainAddIntoAbsoluteParses [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ DdAbsoluteLayout new
		  add: freeWidget;
		  yourself'.
	self assert: root children first treeLabel equals: 'freeWidget'

]

{ #category : 'tests - scroll and overlay' }
DdLayoutParserTest >> testScrollIsParsedWithItsChild [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpScrollableLayout new
		child: a;
		yourself'.
	self assert: root class equals: DdScrollNode.
	self assert: root children size equals: 1.
	self assert: root children first varName asString equals: 'a'.
	self assert: root propertyMessages isEmpty

]

{ #category : 'tests' }
DdLayoutParserTest >> testUnsupportedRootIsOpaque [
	"A layout class the parser does not know. (It used to be SpGridLayout, then SpScrollableLayout -
	both are supported now.)"
	| tree |
	tree := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpUnknownLayout new
		add: a;
		yourself'.
	self assert: tree class equals: DdOpaqueNode

]
