Class {
	#name : 'DdDesignerPresenterTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'helpers' }
DdDesignerPresenterTest >> flushUI [
	WorldMorph doOneCycle.
	(Delay forMilliseconds: 100) wait.
	WorldMorph doOneCycle

]

{ #category : 'helpers' }
DdDesignerPresenterTest >> gridTarget: aCell [
	^ DdDropTarget new
		containerPath: #(  );
		cell: aCell;
		indicator: (0 @ 0 corner: 1 @ 1);
		isNoOp: false;
		yourself

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testAddWidget [
	"What a double click in the palette does: a new variable, its line in initializePresenters and
	its place at the end of the layout."
	| designer |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer addWidget: (DdWidgetRegistry all detect: [ :each | each label = 'Label' ]).
	self assert: (self presenterClass instVarNames includes: #label1).
	self assert: self currentTreeLines last equals: '  label1 #add: #()'.
	self assert: (designer componentTree rootNode findWidgetNamed: 'label1') notNil

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testCanvasClickSelectsNodeInTree [

	| designer canvas |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	canvas := designer workArea.
	"what a click on widget c does to the canvas and the designer"
	canvas selectWidgetNamed: 'c'.
	designer
		onSelectionChanged;
		onCanvasClicked.
	self flushUI.
	self
		assert: designer componentTree selectedNode treeLabel
		equals: 'c [width: 50]'.
	self
		assert: designer componentTree selectedNode path
		equals: #( 3 1 ).
	self
		assert: canvas selectedPresenter
		identicalTo: (canvas rootPreviewPresenter instVarNamed: 'c')

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testContainerSelectionLeavesCanvasSelectionAlone [

	| designer canvas |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	canvas := designer workArea.
	designer componentTree selectNodeAtPath: #( 2 ).
	self flushUI.
	designer componentTree selectNodeAtPath: #( 3 ).
	self flushUI.
	self
		assert: designer componentTree selectedNode treeLabel
		equals: 'Horizontal box'.
	self
		assert: canvas selectedPresenter
		identicalTo: (canvas rootPreviewPresenter instVarNamed: 'b')

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testDragDroppedOn [
	"Drop moves a widget to another grid cell."
	| designer messages |
	self presenterClass compile: 'defaultLayout
	^ SpGridLayout new
		  columnSpacing: 4;
		  add: a atPoint: 1 @ 1;
		  add: b atPoint: 2 @ 1;
		  yourself'.
	messages := OrderedCollection new.
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer componentTree notifier: [ :each | messages add: each ].
	designer dragDropped: #( 1 ) on: (self gridTarget: 1 @ 2).
	self flushUI.
	self assert: messages isEmpty description: messages printString.
	self
		assert: self currentTreeLines
		equals: {
			'Grid columnSpacing:'.
			'  b #add:atPoint: #(''2 @ 1'')'.
			'  a #add:atPoint: #(''1 @ 2'')' }.
	self assert: designer componentTree selectedNode path equals: #( 2 )

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testDropMovesWidgetAndRefreshesEverything [
	| designer target messages |
	messages := OrderedCollection new.
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer componentTree notifier: [ :each | messages add: each ].
	target := DdDropTarget new
		          containerPath: #( 3 );
		          index: 1;
		          indicator: (0 @ 0 corner: 1 @ 1);
		          isNoOp: false;
		          yourself.
	designer dragDropped: #( 1 ) on: target.
	self flushUI.
	self assert: messages isEmpty description: messages printString.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  b #add: #()'. '  Box #newLeftToRight'.
			'    a #add:expand: #(''false'')'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }.
	self
		assert: designer componentTree selectedNode path
		equals: #( 2 1 ).
	self assert: (designer codeEditor currentText indexOfSubCollection:
			 'add: a expand: false;') > 0

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testEditedClass [
	self
		assert: (DdDesignerPresenter onPresenter: self presenterClass) editedClass
		identicalTo: self presenterClass

]

{ #category : 'tests - resizing' }
DdDesignerPresenterTest >> testIsResizing [
	self deny: (DdDesignerPresenter onPresenter: self presenterClass) isResizing

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testPaletteDropAddsANewWidgetAtTheTarget [
	| designer target descriptor messages |
	messages := OrderedCollection new.
	descriptor := DdWidgetRegistry all detect: [ :each |
		              each label = 'Button' ].
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer componentTree notifier: [ :each | messages add: each ].
	target := DdDropTarget new
		          containerPath: #( 3 );
		          index: 2;
		          indicator: (0 @ 0 corner: 1 @ 1);
		          isNoOp: false;
		          yourself.
	designer paletteDropped: descriptor on: target.
	self flushUI.
	self assert: messages isEmpty description: messages printString.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  b #add: #()'. '  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    button1 #add: #()'. '    d #add: #()' }.
	self
		assert: designer componentTree selectedNode path
		equals: #( 3 2 ).
	self assert:
		((self presenterClass allInstVarNames collect: [ :each | each asString ])
			 includes: 'button1')

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testPaletteDroppedOn [
	"Palette drop into a grid cell."
	| designer descriptor messages |
	self presenterClass compile: 'defaultLayout
	^ SpGridLayout new
		  columnSpacing: 4;
		  add: a atPoint: 1 @ 1;
		  add: b atPoint: 2 @ 1;
		  yourself'.
	messages := OrderedCollection new.
	descriptor := DdWidgetRegistry all detect: [ :each | each label = 'Button' ].
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer componentTree notifier: [ :each | messages add: each ].
	designer paletteDropped: descriptor on: (self gridTarget: 1 @ 2).
	self flushUI.
	self assert: messages isEmpty description: messages printString.
	self
		assert: self currentTreeLines
		equals: {
			'Grid columnSpacing:'.
			'  a #add:atPoint: #(''1 @ 1'')'.
			'  b #add:atPoint: #(''2 @ 1'')'.
			'  button1 #add:atPoint: #(''1 @ 2'')' }.
	self assert: designer componentTree selectedNode path equals: #( 3 )

]

{ #category : 'tests - history' }
DdDesignerPresenterTest >> testRedo [
	| designer |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer resized: #( 2 ) handle: #bottom from: (0 @ 0 corner: 100 @ 20) to: (0 @ 0 corner: 100 @ 60).
	designer undo.
	designer redo.
	self assert: (self currentTreeLines includes: '  b #add:height: #(''60'')')

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testRefusedPaletteDropLeavesNoVariableBehind [
"A paned holds two children: the third is refused before the class is touched."

	| designer target descriptor messages names |
	self presenterClass compile:
		'defaultLayout
		^ SpBoxLayout newTopToBottom
		add: (SpPanedLayout newLeftToRight
		add: a;
		add: b;
		yourself);
		yourself'.
	messages := OrderedCollection new.
	names := self presenterClass allInstVarNames size.
	descriptor := DdWidgetRegistry all detect: [ :each |
		              each label = 'Button' ].
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer componentTree notifier: [ :each | messages add: each ].
	target := DdDropTarget new
		          containerPath: #( 1 );
		          index: 1;
		          indicator: (0 @ 0 corner: 1 @ 1);
		          isNoOp: false;
		          yourself.
	designer paletteDropped: descriptor on: target.
	self flushUI.
	self assert: messages size equals: 1.
	self assert: self presenterClass allInstVarNames size equals: names

]

{ #category : 'tests - resizing' }
DdDesignerPresenterTest >> testResizeLabelOf [
	| designer root |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	root := DdLayoutParser new parseMethodSource: self fixture.
	self assert: (designer resizeLabelOf: (root nodeAtPath: #( 2 ))) equals: 'b'.
	self assert: (designer resizeLabelOf: (root nodeAtPath: #( 3 ))) equals: 'a Horizontal box'

]

{ #category : 'tests - resizing' }
DdDesignerPresenterTest >> testResizedHandleFromTo [
	"A widget of a vertical box dragged by its bottom handle gets a fixed height in the code, and
	stays selected."
	| designer |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer resized: #( 2 ) handle: #bottom from: (0 @ 0 corner: 100 @ 20) to: (0 @ 0 corner: 100 @ 60).
	self assert: (self currentTreeLines includes: '  b #add:height: #(''60'')').
	self assert: designer componentTree selectedNode path equals: #( 2 )

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testSelectedNodePath [
	| designer |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	self assert: designer selectedNodePath isNil.
	designer componentTree selectNodeAtPath: #( 3 1 ).
	self flushUI.
	self assert: designer selectedNodePath equals: #( 3 1 )

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testTreeEditRefreshesCodeEditorAndCanvas [

	| designer layoutBefore text messages |
	messages := OrderedCollection new.
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer componentTree notifier: [ :each | messages add: each ].
	layoutBefore := designer workArea rootPreviewPresenter layout.
	designer componentTree selectNodeAtPath: #( 1 ).
	designer componentTree moveSelectionDown.
	self assert: messages isEmpty description: messages printString.
	text := designer codeEditor currentText.
	self assert: (text indexOfSubCollection: 'add: b;') > 0.
	self assert: (text indexOfSubCollection: 'add: b;')
		< (text indexOfSubCollection: 'add: a expand: false;').
	self
		deny: designer workArea rootPreviewPresenter layout
		identicalTo: layoutBefore.
	WorldMorph doOneCycle

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testTreeIsLoadedForEditedClass [
	| designer |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	self
		assert: designer componentTree treePresenter roots size
		equals: 1.
	WorldMorph doOneCycle

]

{ #category : 'tests' }
DdDesignerPresenterTest >> testTreeSelectionSelectsWidgetOnCanvas [

	| designer canvas |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	canvas := designer workArea.
	designer componentTree selectNodeAtPath: #( 2 ).
	self flushUI.
	self
		assert: canvas selectedPresenter
		identicalTo: (canvas rootPreviewPresenter instVarNamed: 'b').
	self
		assert: designer componentTree selectedNode treeLabel
		equals: 'b'

]

{ #category : 'tests - history' }
DdDesignerPresenterTest >> testUndo [
	"Every change made through the designer is one step back."
	| designer |
	designer := DdDesignerPresenter onPresenter: self presenterClass.
	designer resized: #( 2 ) handle: #bottom from: (0 @ 0 corner: 100 @ 20) to: (0 @ 0 corner: 100 @ 60).
	designer undo.
	self assert: (self currentTreeLines includes: '  b #add: #()').
	self assert: (designer codeEditor currentText asString includesSubstring: 'add: b;')

]
