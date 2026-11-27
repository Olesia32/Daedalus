"
Common ground of the Daedalus tests. presenterClass is a real, named presenter class with five buttons a..e - created on first use and removed after the test - for the tests that edit, compile and build a form. The fixtures are the layouts several test classes share.
"
Class {
	#name : 'DdTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'presenterClass'
	],
	#category : 'Daedalus-Tests-Support',
	#package : 'Daedalus-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
DdTestCase class >> isAbstract [
	^ self == DdTestCase

]

{ #category : 'temporary class' }
DdTestCase class >> newPresenterClassNamed: aSymbol [
	"A small presenter class with five labelled buttons a..e; e is not in the layout.
	Also handy for trying things by hand: DdTestCase newPresenterClassNamed: #DdScratchPresenter"
	| aClass |
	Smalltalk at: aSymbol ifPresent: [ :old | old removeFromSystem ].
	aClass := SpPresenter << aSymbol
		slots: { #a. #b. #c. #d. #e };
		package: 'Daedalus-Tests';
		install.
	aClass compile: 'initializePresenters
	super initializePresenters.
	a := self newButton.
	a label: ''a''.
	b := self newButton.
	b label: ''b''.
	c := self newButton.
	c label: ''c''.
	d := self newButton.
	d label: ''d''.
	e := self newButton.
	e label: ''e'''.
	aClass compile: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  spacing: 10;
		  add: a expand: false;
		  add: b;
		  add: (SpBoxLayout newLeftToRight
				   add: c width: 50;
				   add: d;
				   yourself);
		  yourself'.
	^ aClass

]

{ #category : 'fixtures' }
DdTestCase >> absoluteFormFixture [
	^ 'defaultLayout
	^ DdAbsoluteLayout new
		  add: nameLabel atPoint: 20 @ 20 extent: 80 @ 25;
		  add: nameField atPoint: 110 @ 20;
		  add: okButton bounds: (110 @ 60 corner: 190 @ 90);
		  yourself'

]

{ #category : 'helpers' }
DdTestCase >> assertAdaptersBuilt: names in: aPresenter [
	names do: [ :each |
		self
			assert: (aPresenter instVarNamed: each) adapter notNil
			description: each , ' has no adapter, so it was not built' ]

]

{ #category : 'helpers' }
DdTestCase >> buildPresenter [
	"The same path the canvas takes: a new instance of the edited class, then build."
	| presenter |
	presenter := self presenterClass new.
	presenter build.
	^ presenter

]

{ #category : 'helpers' }
DdTestCase >> currentTreeLines [
	^ (DdLayoutParser new parseMethodSource:
		   (self presenterClass >> #defaultLayout) sourceCode) treeString lines asArray

]

{ #category : 'fixtures' }
DdTestCase >> deprecatedGridFormFixture [
	"at: and at:span: are the old names of atPoint: and atPoint:span:."
	^ 'defaultLayout
	^ SpGridLayout new
		  add: nameLabel at: 1 @ 1;
		  add: nameField at: 2 @ 1 span: 1 @ 1;
		  yourself'

]

{ #category : 'helpers' }
DdTestCase >> editorOn: aSource [
	^ DdLayoutEditor new
		  setSource: aSource;
		  yourself

]

{ #category : 'fixtures' }
DdTestCase >> fixture [
	"The layout of the temporary class, as text: a, b and a row with c and d."
	^ 'defaultLayout
	^ SpBoxLayout newTopToBottom
	spacing: 10;
	add: a expand: false;
	add: b;
	add: (SpBoxLayout newLeftToRight
	add: c width: 50;
	add: d;
	yourself);
	yourself'

]

{ #category : 'fixtures' }
DdTestCase >> gridFormFixture [
	^ 'defaultLayout
	^ SpGridLayout new
		  columnSpacing: 4;
		  add: nameLabel atPoint: 1 @ 1;
		  add: nameField atPoint: 2 @ 1;
		  add: buttons atPoint: 1 @ 2 span: 2 @ 1;
		  yourself'

]

{ #category : 'helpers' }
DdTestCase >> handlesOfFirstChildIn: aSource [
	^ (DdLayoutParser new parseMethodSource: aSource) children first resizeHandles

]

{ #category : 'helpers' }
DdTestCase >> linesOf: anEditor [
	^ anEditor root treeString lines asArray

]

{ #category : 'fixtures' }
DdTestCase >> mixedFixture [
	"A widget and a grid side by side; c spans two rows."
	^ 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: (SpGridLayout new
				   columnSpacing: 4;
				   add: b atPoint: 1 @ 1;
				   add: c atPoint: 2 @ 1 span: 1 @ 2;
				   yourself);
		  yourself'

]

{ #category : 'fixtures' }
DdTestCase >> panedFixture [
	^ 'defaultLayout
	^ SpBoxLayout newTopToBottom
	add: (SpPanedLayout newLeftToRight
	positionOfSlider: 0.3;
	add: a;
	add: b;
	yourself);
	add: c expand: false;
	yourself'

]

{ #category : 'fixtures' }
DdTestCase >> panedWithOneChildFixture [
	^ 'defaultLayout
	^ SpBoxLayout newTopToBottom
	add: (SpPanedLayout newLeftToRight
	add: a;
	yourself);
	add: c expand: false;
	yourself'

]

{ #category : 'helpers' }
DdTestCase >> parse: aLayoutExpression [
	^ DdLayoutParser new parseMethodSource: 'defaultLayout
	^ ' , aLayoutExpression

]

{ #category : 'temporary class' }
DdTestCase >> presenterClass [
	"Made on first use, so the tests that only read source pay nothing; removed in tearDown."
	^ presenterClass ifNil: [ presenterClass := self class newPresenterClassNamed: #DdTmpFormPresenter ]

]

{ #category : 'helpers' }
DdTestCase >> property: aSelector of: aNode [
	^ aNode layoutProperties detect: [ :each | each selector = aSelector ]

]

{ #category : 'running' }
DdTestCase >> tearDown [
	presenterClass ifNotNil: [ :aClass | aClass isObsolete ifFalse: [ aClass removeFromSystem ] ].
	presenterClass := nil.
	super tearDown

]

{ #category : 'fixtures' }
DdTestCase >> threeColumnGeometry [
	"Three 100px columns 10px apart from x = 0; one 40px row, then a 0px one (an empty row of a
	non-homogeneous grid), then a 40px one, 5px apart from y = 0."
	^ DdGridCellGeometry
		columns: #( 0 110 220 )
		widths: #( 100 100 100 )
		columnSpacing: 10
		rows: #( 0 45 50 )
		heights: #( 40 0 40 )
		rowSpacing: 5

]

{ #category : 'fixtures' }
DdTestCase >> twoInARow [
	^ self editorOn: 'defaultLayout
	^ SpGridLayout new
		add: a atPoint: 1 @ 1;
		add: b atPoint: 2 @ 1;
		yourself'

]
