Class {
	#name : 'DdLayoutEditorTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'helpers' }
DdLayoutEditorTest >> aRow: n [
	^ self row: 'a #add:expand: #(''false'')' level: n

]

{ #category : 'private' }
DdLayoutEditorTest >> argumentsOf: aNode [
	^ aNode constraintArguments collect: [ :each | each reject: [ :char | char isSeparator ] ]

]

{ #category : 'helpers' }
DdLayoutEditorTest >> assertTree: anEditor equals: expectedLines [
	self
		assert: anEditor root treeString lines asArray
		equals: expectedLines asArray

]

{ #category : 'helpers' }
DdLayoutEditorTest >> bRow: n [
	^ self row: 'b #add: #()' level: n

]

{ #category : 'helpers' }
DdLayoutEditorTest >> boxRow: n [
	^ self row: 'Box #newLeftToRight' level: n

]

{ #category : 'private' }
DdLayoutEditorTest >> boxWith: anAddLine [
	^ self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		' , anAddLine , ';
		add: other;
		yourself'

]

{ #category : 'helpers' }
DdLayoutEditorTest >> cRow: n [
	^ self row: 'c #add:width: #(''50'')' level: n

]

{ #category : 'private' }
DdLayoutEditorTest >> completeBoxValues: aDictionary [
	| values |
	values := Dictionary new.
	values at: #expand put: true; at: #fill put: true; at: #padding put: 0; at: #height put: nil.
	values addAll: aDictionary.
	(values at: #height) ifNotNil: [ values at: #expand put: false ].
	^ values

]

{ #category : 'helpers' }
DdLayoutEditorTest >> dRow: n [
	^ self row: 'd #add: #()' level: n

]

{ #category : 'helpers' }
DdLayoutEditorTest >> eRow: n [
	^ self row: 'e #add: #()' level: n

]

{ #category : 'fixtures' }
DdLayoutEditorTest >> editor [
	^ DdLayoutEditor on: self fixture

]

{ #category : 'helpers' }
DdLayoutEditorTest >> rootRow [
	^ self row: 'Box #newTopToBottom spacing:' level: 0

]

{ #category : 'helpers' }
DdLayoutEditorTest >> row: aString level: n [
	^ (String new: n * 2 withAll: Character space) , aString

]

{ #category : 'private' }
DdLayoutEditorTest >> selectorAfterSetting: aDictionary [
	| editor |
	editor := self boxWith: 'add: a'.
	editor setConstraints: aDictionary at: #( 1 ).
	self assert: (editor constraintValuesAt: #( 1 )) equals: (self completeBoxValues: aDictionary).
	^ (editor nodeAt: #( 1 )) addMessage selector

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testAbsoluteMoveKeepsAnExtentGivenAsBounds [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		removeAll;
		add: a bounds: (10 @ 20 extent: 80 @ 30);
		yourself'.
	editor moveAt: #( 1 ) toAbsoluteAt: #(  ) point: 50 @ 60.
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:atPoint:extent:.
	self assert: ((editor constraintValuesAt: #( 1 )) at: #extent) equals: 80 @ 30

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testAbsolutePositionAndExtent [
	| editor values |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		removeAll;
		add: a atPoint: 112.0 @ 59.0;
		yourself'.
	values := editor constraintValuesAt: #( 1 ).
	self assert: (values at: #position) equals: 112 @ 59.
	self assert: (values at: #extent) isNil.
	editor setConstraints: { #position -> (10 @ 20). #extent -> (80 @ 30) } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:atPoint:extent:.
	editor setConstraints: { #position -> (10 @ 20) } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:atPoint:

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testAbsoluteReadsBoundsAndConstraintsBlocks [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		removeAll;
		add: a bounds: (10 @ 20 extent: 80 @ 30);
		add: b withConstraints: [ :constraints | constraints position: 5 @ 5; extent: 40 @ 20 ];
		yourself'.
	self assert: ((editor constraintValuesAt: #( 1 )) at: #position) equals: 10 @ 20.
	self assert: ((editor constraintValuesAt: #( 1 )) at: #extent) equals: 80 @ 30.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #extent) equals: 40 @ 20

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testAddContainerInsideSelectedContainer [
	| e path |
	e := DdLayoutEditor on: self fixture.
	path := e addContainer: #verticalBox near: #( 3 ).
	self assert: path equals: #( 3 3 ).
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  b #add: #()'. '  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()'. '    Box #newTopToBottom spacing:' }

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testAddContainerNear [
	"Add container after widget."
	| e path |
	e := DdLayoutEditor on: self fixture.
	path := e addContainer: #horizontalBox near: #( 1 ).
	self assert: path equals: #( 2 ).
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  Box #newLeftToRight spacing:'. '  b #add: #()'. '  Box #newLeftToRight'.
			'    c #add:width: #(''50'')'. '    d #add: #()' }

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testAddContainerToFullPanedFails [
	self
		should: [
				(DdLayoutEditor on: self panedFixture)
					addContainer: #verticalBox
					near: #( 1 1 ) ]
		raise: Error

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testAlignedChildKeepsItsSpan [
	| editor |
	editor := self twoColumnGrid.
	editor setConstraints: { #cell -> (1 @ 2). #span -> (2 @ 1). #hAlign -> #start } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) gridSpan equals: 2 @ 1.
	self assert: (editor nodeAt: #( 1 )) gridPosition equals: 1 @ 2

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testApplyMoveKeepsAllWidgetsAndBuilds [
	| editor presenter |
	editor := DdLayoutEditor forClass: self presenterClass.
	editor moveAt: #( 2 ) toBoxAt: #( 3 ) index: 1.
	editor applyTo: self presenterClass.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  Box #newLeftToRight'. '    b #add: #()'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }.
	presenter := self buildPresenter.
	self assertAdaptersBuilt: #( 'a' 'b' 'c' 'd' ) in: presenter

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testApplyRejectsUnknownVariable [
	| before editor |
	before := (self presenterClass >> #defaultLayout) sourceCode.
	editor := (DdLayoutEditor forClass: self presenterClass)
		          insertWidget: 'zzz'
		          into: #(  )
		          at: 1.
	self should: [ editor applyTo: self presenterClass ] raise: Error.
	self
		assert: (self presenterClass >> #defaultLayout) sourceCode
		equals: before

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testApplyTo [
	"Edit and apply grid."
	| presenter |
	self presenterClass compile: 'defaultLayout
	^ SpGridLayout new
		  columnSpacing: 4;
		  add: a atPoint: 1 @ 1;
		  add: b atPoint: 2 @ 1;
		  yourself'.
	(DdLayoutEditor forClass: self presenterClass)
		insertGridWidget: 'c' into: #(  ) atPosition: 1 @ 2 span: 2 @ 1;
		applyTo: self presenterClass.
	self
		assert: self currentTreeLines
		equals: {
			'Grid columnSpacing:'.
			'  a #add:atPoint: #(''1 @ 1'')'.
			'  b #add:atPoint: #(''2 @ 1'')'.
			'  c #add:atPoint:span: #(''1 @ 2'' ''2 @ 1'')' }.
	presenter := self buildPresenter.
	#( 'a' 'b' 'c' ) do: [ :each |
		self
			assert: (presenter instVarNamed: each) adapter notNil
			description: each , ' was not built' ]

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testBaselineAndFormatRoundTrip [
	| e expected |
	e := self editor.
	expected := {
		            self rootRow.
		            (self aRow: 1).
		            (self bRow: 1).
		            (self boxRow: 1).
		            (self cRow: 2).
		            (self dRow: 2) }.
	self assertTree: e equals: expected.
	self assertTree: (DdLayoutEditor on: e source) equals: expected

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testBoxAlignmentRoundTrips [
	| editor horizontal |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newLeftToRight
		vAlignCenter;
		add: a expand: false;
		yourself'.
	horizontal := self property: #hAlign of: editor root.
	self assert: (editor valueOf: horizontal at: #(  )) equals: #none.
	self assert: (editor valueOf: (self property: #vAlign of: editor root) at: #(  )) equals: #center.
	editor set: horizontal to: #end at: #(  ).
	self assert: (editor valueOf: horizontal at: #(  )) equals: #end.
	self assert: (editor root propertyMessages collect: [ :each | each selector ]) asArray
		equals: #( #hAlignEnd #vAlignCenter ).
	editor set: horizontal to: #none at: #(  ).
	self assert: (editor root propertyMessages collect: [ :each | each selector ]) asArray
		equals: #( #vAlignCenter )

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testChildAlignmentRoundTrips [
	| editor values |
	editor := self twoColumnGrid.
	editor setConstraints: { #cell -> (1 @ 1). #hAlign -> #end. #vAlign -> #center } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:withConstraints:.
	values := editor constraintValuesAt: #( 1 ).
	self assert: (values at: #cell) equals: 1 @ 1.
	self assert: (values at: #hAlign) equals: #end.
	self assert: (values at: #vAlign) equals: #center.
	editor setConstraints: { #cell -> (1 @ 1) } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:atPoint:

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testClearingANumberRemovesIt [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		spacing: 6;
		add: a;
		yourself'.
	editor set: (self property: #spacing: of: editor root) to: nil at: #(  ).
	self assert: editor root propertyMessages isEmpty.
	self assert: editor root children size equals: 1

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testContainerAndWidgetInsertionOnReconstructedSourceActuallyTakeEffect [
"Same reproduction for the other two operations she reported broken: adding a container and
inserting a new widget, one after another, on source that came through the reconstructor."

	| e |
	e := DdLayoutEditor on:
		     'defaultLayout
		| tmp1 |
		tmp1 := SpBoxLayout newTopToBottom.
		tmp1 add: a; add: b.
		^ tmp1 yourself'.
	e insertContainer: #verticalBox into: #(  ) at: 3.
	self assert: e root children size equals: 3.
	self assert: e root children third class equals: DdBoxNode.
	e insertWidget: 'c' into: #( 3 ) at: 1.
	self assert: (e nodeAt: #( 3 1 )) varName equals: 'c'.
	self assert: (e source indexOfSubCollection: 'add: c') > 0

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testCreatePanedAndFillItByMoves [
	"The real use case: create a paned, drag two widgets into it, apply, build."

	| presenter editor |
	editor := DdLayoutEditor forClass: self presenterClass.
		"root: a, b, box  ->  a, b, paned, box"
	editor addContainer: #horizontalPaned near: #( 2 ).
	"a goes into the paned (now third); after that the paned is second, and b goes in after a"
	editor moveAt: #( 1 ) toBoxAt: #( 3 ) index: 1.
	editor moveAt: #( 1 ) toBoxAt: #( 2 ) index: 2.
	editor applyTo: self presenterClass.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  Paned #newLeftToRight positionOfSlider:'.
			'    a #add: #()'. '    b #add: #()'. '  Box #newLeftToRight'.
			'    c #add:width: #(''50'')'. '    d #add: #()' }.
	presenter := self buildPresenter.
	#( 'a' 'b' 'c' 'd' ) do: [ :each |
			self
				assert: (presenter instVarNamed: each) adapter notNil
				description: each , ' was not built' ]

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testEditAndApplyAbsolute [
	| presenter |
	self presenterClass compile: 'defaultLayout
	^ DdAbsoluteLayout new
		  add: a atPoint: 10 @ 10;
		  yourself'.
	(DdLayoutEditor forClass: self presenterClass)
		insertAbsoluteWidget: 'b' into: #(  ) atPoint: 50 @ 50 extent: 100 @ 30;
		applyTo: self presenterClass.
	self
		assert: self currentTreeLines
		equals: {
			'Absolute'.
			'  a #add:atPoint: #(''10 @ 10'')'.
			'  b #add:atPoint:extent: #(''50 @ 50'' ''100 @ 30'')' }.
	presenter := self buildPresenter.
	#( 'a' 'b' ) do: [ :each |
		self
			assert: (presenter instVarNamed: each) adapter notNil
			description: each , ' was not built' ]

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testEditAndApplyPaned [

	| presenter |
	self presenterClass compile: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpPanedLayout newLeftToRight
			positionOfSlider: 0.3;
			add: a;
			add: b;
			yourself);
		add: c expand: false;
		yourself'.
	(DdLayoutEditor forClass: self presenterClass)
		moveDownAt: #( 1 1 );
		applyTo: self presenterClass.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom'. '  Paned #newLeftToRight positionOfSlider:'.
			'    b #add: #()'. '    a #add: #()'. '  c #add:expand: #(''false'')' }.
	presenter := self buildPresenter.
	#( 'a' 'b' 'c' ) do: [ :each |
			self
				assert: (presenter instVarNamed: each) adapter notNil
				description: each , ' was not built' ]

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testEditingDecompiledSourceProducesCleanNestedCode [
"The self-healing property: once edited, a decompiled method is written back as a clean cascade."

	| e |
	e := DdLayoutEditor on:
		     'defaultLayout
		| tmp2 tmp4 |
		tmp2 := SpBoxLayout newTopToBottom.
		tmp2
		spacing: 10;
		add: a expand: false;
		add: b.
		tmp4 := SpBoxLayout newLeftToRight.
		tmp4
		add: c width: 50;
		add: d.
		tmp2 add: tmp4 yourself.
		^ tmp2 yourself'.
	e moveDownAt: #( 1 ).
	self
		assert: e root treeString lines asArray
		equals:
			{ 'Box #newTopToBottom spacing:'. '  b #add: #()'. '  a #add:expand: #(''false'')'.
			'  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }.
	self assert: (e source indexOfSubCollection: 'tmp') equals: 0

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testEmptyContainersBuild [
	"Probe: does Spec2 build empty boxes and an empty paned at all?"

	| presenter |
	self presenterClass compile:
		'defaultLayout
		^ SpBoxLayout newTopToBottom
		add: a;
		add: (SpBoxLayout newLeftToRight spacing: 4; yourself);
		add: (SpPanedLayout newLeftToRight positionOfSlider: 0.5; yourself);
		yourself'.
	presenter := self buildPresenter.
	self assert: (presenter instVarNamed: 'a') adapter notNil

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testEqualRowsAndSpanInOneEdit [
	| editor |
	editor := self twoInARow.
	self deny: editor root isRowHomogeneous.
	editor setGridRowsHomogeneousAt: #(  ).
	editor setGridCellAt: #( 1 ) position: 1 @ 1 span: 1 @ 2.
	self assert: editor root isRowHomogeneous.
	self assert: (editor nodeAt: #( 1 )) gridSpan equals: 1 @ 2.
	self assert: (editor source includesSubstring: 'beRowHomogeneous')

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testExpandingColumnsRoundTrip [
	| editor columns |
	editor := self twoColumnGrid.
	columns := self property: #column:expand: of: editor root.
	self assert: (editor valueOf: columns at: #(  )) equals: #(  ).
	editor set: columns to: #( 3 2 2 ) at: #(  ).
	self assert: (editor valueOf: columns at: #(  )) equals: #( 2 3 ).
	self assert: (editor root propertyMessages select: [ :each | each selector = #column:expand: ]) size equals: 2.
	self assert: editor root children size equals: 2.
	editor set: columns to: #(  ) at: #(  ).
	self assert: (editor valueOf: columns at: #(  )) equals: #(  ).
	self assert: (editor root propertyMessages collect: [ :each | each selector ]) asArray
		equals: #( #beColumnNotHomogeneous )

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testExplicitCenterReadsAsCenterAndIsDroppedOnWrite [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpOverlayLayout new
		child: a;
		addOverlay: b withConstraints: [ :constraints | constraints hAlignCenter; vAlignEnd ];
		yourself'.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #hAlign) equals: #center.
	editor setConstraints: { #vAlign -> #end. #hAlign -> #center } asDictionary at: #( 2 ).
	self deny: (editor source includesSubstring: 'hAlignCenter').
	self assert: (editor source includesSubstring: 'vAlignEnd')

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testFormsTheDesignerCannotEditReadAsNil [
	self assert: (self valuesFor: 'add: a expand: someFlag') isNil.
	self assert: (self valuesFor: 'add: a withConstraints: [ :c | c expand: someFlag ]') isNil

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testFrameIsParsedAndItsTitleEdited [
	| editor title |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpFrameLayout new label: ''Details''; add: a; yourself);
		yourself'.
	self assert: (editor nodeAt: #( 1 )) class equals: DdFrameNode.
	self assert: (editor nodeAt: #( 1 1 )) varName asString equals: 'a'.
	title := (editor nodeAt: #( 1 )) layoutProperties first.
	self assert: (editor valueOf: title at: #( 1 )) equals: 'Details'.
	editor set: title to: 'Task' at: #( 1 ).
	self assert: (editor valueOf: title at: #( 1 )) equals: 'Task'.
	self assert: (editor nodeAt: #( 1 1 )) varName asString equals: 'a'

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testFrameIsWrapOnlyAndHoldsOneChild [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		add: b;
		yourself'.
	self should: [ editor addContainer: #frame near: #(  ) ] raise: Error.
	editor wrapAt: #( 1 ) in: #frame.
	self assert: (editor nodeAt: #( 1 )) class equals: DdFrameNode.
	self assert: (editor nodeAt: #( 1 1 )) addMessage selector equals: #add:.
	self should: [ editor insertWidget: 'c' into: #( 1 ) at: 2 ] raise: Error

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testGenericInsertIntoAbsoluteIsRejected [
	self
		should: [ (DdLayoutEditor on: self absoluteFormFixture) insertWidget: 'x' into: #(  ) at: 1 ]
		raise: Error

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testGenericInsertIntoGridIsRejected [
	self
		should: [ (DdLayoutEditor on: self gridFormFixture) insertWidget: 'x' into: #(  ) at: 1 ]
		raise: Error

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testGenericMoveIntoGridIsRejected [
	| e |
	e := DdLayoutEditor on: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: (SpGridLayout new columnSpacing: 4; add: b atPoint: 1 @ 1; yourself);
		  yourself'.
	self should: [ e moveAt: #( 1 ) toBoxAt: #( 2 ) index: 1 ] raise: Error

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testGridCellAndSpan [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpGridLayout new
		add: a atPoint: 1 @ 1;
		add: b atPoint: 2 @ 2;
		yourself'.
	editor setConstraints: { #cell -> (1 @ 2). #span -> (1 @ 1) } asDictionary at: #( 1 ).
	self assert: ((editor constraintValuesAt: #( 1 )) at: #cell) equals: 1 @ 2.
	self should: [ editor setConstraints: { #cell -> (1 @ 2). #span -> (2 @ 1) } asDictionary at: #( 1 ) ]
		raise: Error

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testGridMoveAndSwapKeepAlignment [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpGridLayout new
		add: a withConstraints: [ :constraints | constraints position: 1 @ 1; hAlignEnd ];
		add: b atPoint: 2 @ 1;
		yourself'.
	editor moveAt: #( 1 ) toGridAt: #(  ) cell: 1 @ 2.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #hAlign) equals: #end.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #cell) equals: 1 @ 2.
	editor swapGridCells: #( 2 ) with: #( 1 ).
	self assert: ((editor constraintValuesAt: #( 2 )) at: #hAlign) equals: #end.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #cell) equals: 2 @ 1

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testGridRowsAreNotHomogeneousByDefault [
	| editor rows |
	editor := self editorOn: 'defaultLayout
	^ SpGridLayout new
		add: a atPoint: 1 @ 1;
		yourself'.
	rows := self property: #beRowHomogeneous of: editor root.
	self deny: (editor valueOf: rows at: #(  )).
	editor set: rows to: true at: #(  ).
	self assert: (editor root propertyMessages collect: [ :each | each selector ]) asArray
		equals: #( #beRowHomogeneous ).
	editor set: rows to: false at: #(  ).
	self assert: editor root propertyMessages isEmpty

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testHorizontalBoxGetsWidth [
	| editor node |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newLeftToRight
		add: a;
		yourself'.
	editor setBoxSizeAt: #( 1 ) size: 120.
	node := editor nodeAt: #( 1 ).
	self assert: node addMessage selector equals: #add:width:.
	self assert: (self argumentsOf: node) equals: #( '120' )

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testHorizontalBoxUsesWidth [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newLeftToRight
		add: a;
		yourself'.
	editor setConstraints: { #width -> 90 } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:width:.
	self assert: ((editor constraintValuesAt: #( 1 )) at: #width) equals: 90

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testInsertAbsoluteWidgetAtPointOnly [
	| e |
	e := DdLayoutEditor on: self absoluteFormFixture.
	e insertAbsoluteWidget: 'newLabel' into: #(  ) atPoint: 5 @ 5 extent: nil.
	self assert: e root children size equals: 4.
	self assert: e root children last treeLabel equals: 'newLabel [atPoint: 5 @ 5]'

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testInsertAbsoluteWidgetIntoAtPointExtent [
	"Insert absolute widget with extent."
	| e |
	e := DdLayoutEditor on: self absoluteFormFixture.
	e insertAbsoluteWidget: 'newButton' into: #(  ) atPoint: 5 @ 5 extent: 60 @ 20.
	self assert: e root children last treeLabel equals: 'newButton [atPoint: 5 @ 5 extent: 60 @ 20]'

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testInsertAbsoluteWidgetRejectsNonAbsoluteTarget [
	self
		should: [
			(DdLayoutEditor on: 'defaultLayout
			^ SpBoxLayout newTopToBottom add: a; yourself')
				insertAbsoluteWidget: 'x' into: #(  ) atPoint: 0 @ 0 extent: nil ]
		raise: Error

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testInsertAbsoluteWidgetsCanOverlap [
	"Unlike a grid cell, dropping two widgets on the same spot is allowed - the later one just
	draws on top. Nothing gets displaced."
	| e |
	e := DdLayoutEditor on: self absoluteFormFixture.
	e insertAbsoluteWidget: 'overlap1' into: #(  ) atPoint: 20 @ 20 extent: nil.
	self assert: e root children size equals: 4.
	self assert: (e root children anySatisfy: [ :each | each varName = 'nameLabel' ])

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testInsertContainerAtEnd [
	| e |
	e := DdLayoutEditor on: self fixture.
	e insertContainer: #verticalBox into: #(  ) at: 4.
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  b #add: #()'. '  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()'. '  Box #newTopToBottom spacing:' }

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testInsertContainerIntoAt [
	"Insert paned at front."
	| e |
	e := DdLayoutEditor on: self fixture.
	e insertContainer: #horizontalPaned into: #(  ) at: 1.
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom spacing:'. '  Paned #newLeftToRight positionOfSlider:'.
			'  a #add:expand: #(''false'')'. '  b #add: #()'. '  Box #newLeftToRight'.
			'    c #add:width: #(''50'')'. '    d #add: #()' }

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testInsertGridWidgetAlwaysUsesModernSelectorEvenIntoADeprecatedStyleGrid [
	| e |
	e := DdLayoutEditor on: self deprecatedGridFormFixture.
	e insertGridWidget: 'submitButton' into: #(  ) atPosition: 1 @ 2 span: nil.
	self assert: e root children last treeLabel equals: 'submitButton [atPoint: 1 @ 2]'

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testInsertGridWidgetAtNewCell [
	| e |
	e := DdLayoutEditor on: self gridFormFixture.
	e insertGridWidget: 'passwordField' into: #(  ) atPosition: 2 @ 2 span: nil.
	self assert: e root children size equals: 4.
	self assert: e root children last treeLabel equals: 'passwordField [atPoint: 2 @ 2]'

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testInsertGridWidgetIntoAtPositionSpan [
	"Insert grid widget with span."
	| e |
	e := DdLayoutEditor on: self gridFormFixture.
	e insertGridWidget: 'footer' into: #(  ) atPosition: 1 @ 3 span: 2 @ 1.
	self assert: e root children last treeLabel equals: 'footer [atPoint: 1 @ 3 span: 2 @ 1]'

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testInsertGridWidgetReplacesExistingOccupant [
	| e |
	e := DdLayoutEditor on: self gridFormFixture.
	e insertGridWidget: 'newLabel' into: #(  ) atPosition: 1 @ 1 span: nil.
	self assert: e root children size equals: 3.
	self assert: (e root children anySatisfy: [ :each | each varName = 'nameLabel' ]) not.
	self assert: (e root children first varName) equals: 'nameField'.
	self assert: (e root children last varName) equals: 'newLabel'

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testInsertIntoEmptyBox [
	| e |
	e := DdLayoutEditor on:
		     'defaultLayout
		^ SpBoxLayout newTopToBottom spacing: 5; yourself'.
	e insertWidget: 'e' into: #(  ) at: 1.
	self assertTree: e equals: {
			self rootRow.
			(self eRow: 1) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testInsertWidgetAtEnd [
	| e |
	e := self editor insertWidget: 'e' into: #(  ) at: 4.
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self bRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2).
			(self eRow: 1) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testInsertWidgetInMiddle [
	| e |
	e := self editor insertWidget: 'e' into: #(  ) at: 2.
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self eRow: 1).
			(self bRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2) }

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testInsertWidgetIntoAt [
	"Apply inserted widget gets built."
	| editor presenter |
	editor := DdLayoutEditor forClass: self presenterClass.
	editor insertWidget: 'e' into: #(  ) at: 2.
	editor applyTo: self presenterClass.
	presenter := self buildPresenter.
	self assertAdaptersBuilt: #( 'a' 'b' 'c' 'd' 'e' ) in: presenter

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testInsertWidgetIntoNestedBox [
	| e |
	e := self editor insertWidget: 'e' into: #( 3 ) at: 3.
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self bRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2).
			(self eRow: 2) }

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testInvalidValuesAreRefused [
	| editor spacing |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		yourself'.
	spacing := self property: #spacing: of: editor root.
	self should: [ editor set: spacing to: -1 at: #(  ) ] raise: Error.
	self should: [ editor set: spacing to: 2.5 at: #(  ) ] raise: Error.
	self assert: editor root propertyMessages isEmpty

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testInvalidValuesChangeNothing [
	| editor |
	editor := self boxWith: 'add: a expand: false'.
	self should: [ editor setConstraints: { #padding -> -2 } asDictionary at: #( 1 ) ] raise: Error.
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:expand:

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testMoveAtToAbsoluteAtPoint [
	"Move widget into absolute layout at a point."
	| e |
	e := DdLayoutEditor on: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: (DdAbsoluteLayout new add: b atPoint: 10 @ 10; yourself);
		  yourself'.
	e moveAt: #( 1 ) toAbsoluteAt: #( 2 ) point: 40 @ 50.
	self assert: e root children size equals: 1.
	self assert: (e nodeAt: #( 1 2 )) treeLabel equals: 'a [atPoint: 40 @ 50]'

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testMoveAtToBoxAtIndex [
	"Grid child moved into a box becomes plain add."
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpGridLayout new
			add: a withConstraints: [ :constraints | constraints position: 1 @ 1; hAlignEnd ];
			yourself);
		yourself'.
	editor moveAt: #( 1 1 ) toBoxAt: #(  ) index: 1.
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testMoveAtToGridAtCell [
	"Move into a grid needs a grid."
	self
		should: [ (DdLayoutEditor on: self mixedFixture) moveAt: #( 1 ) toGridAt: #(  ) cell: 1 @ 1 ]
		raise: Error.
	self
		should: [ (DdLayoutEditor on: self mixedFixture) moveAt: #( 2 ) toGridAt: #( 2 ) cell: 5 @ 5 ]
		raise: Error

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveDownAt [
	"Move down."
	| e |
	e := self editor moveDownAt: #( 1 ).
	self assertTree: e equals: {
			self rootRow.
			(self bRow: 1).
			(self aRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2) }

]

{ #category : 'tests - paned' }
DdLayoutEditorTest >> testMoveDownInsidePaned [
	| e |
	e := DdLayoutEditor on: self panedFixture.
	e moveDownAt: #( 1 1 ).
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom'. '  Paned #newLeftToRight positionOfSlider:'.
			'    b #add: #()'. '    a #add: #()'. '  c #add:expand: #(''false'')' }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveDownLastChildFails [
	self should: [ self editor moveDownAt: #( 3 ) ] raise: Error

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testMoveIntoATakenCellIsRefused [
	self
		should: [ (DdLayoutEditor on: self mixedFixture) moveAt: #( 1 ) toGridAt: #( 2 ) cell: 1 @ 1 ]
		raise: Error.
	"2@2 is covered by c's span"
	self
		should: [ (DdLayoutEditor on: self mixedFixture) moveAt: #( 1 ) toGridAt: #( 2 ) cell: 2 @ 2 ]
		raise: Error

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveIntoItselfFails [
	self
		should: [ self editor moveAt: #( 3 ) toBoxAt: #( 3 ) index: 1 ]
		raise: Error

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveIntoNestedBox [
	| e |
	e := self editor moveAt: #( 2 ) toBoxAt: #( 3 ) index: 1.
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self boxRow: 1).
			(self bRow: 2).
			(self cRow: 2).
			(self dRow: 2) }

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testMoveIntoNonAbsoluteContainerIsRefused [
	self
		should: [
			(DdLayoutEditor on: 'defaultLayout
			^ SpBoxLayout newTopToBottom add: a; add: b; yourself')
				moveAt: #( 1 ) toAbsoluteAt: #(  ) point: 0 @ 0 ]
		raise: Error

]

{ #category : 'tests - paned' }
DdLayoutEditorTest >> testMoveIntoPanedDropsConstraints [
	| e |
	e := DdLayoutEditor on: self panedWithOneChildFixture.
	e moveAt: #( 2 ) toBoxAt: #( 1 ) index: 2.
	self
		assert: (self linesOf: e)
		equals: { 'Box #newTopToBottom'. '  Paned #newLeftToRight'.
			'    a #add: #()'. '    c #add: #()' }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveOutOfNestedBox [
	| e |
	e := self editor moveAt: #( 3 2 ) toBoxAt: #(  ) index: 1.
	self assertTree: e equals: {
			self rootRow.
			(self dRow: 1).
			(self aRow: 1).
			(self bRow: 1).
			(self boxRow: 1).
			(self cRow: 2) }

]

{ #category : 'tests - paned' }
DdLayoutEditorTest >> testMoveOutOfPaned [
	| e |
	e := DdLayoutEditor on: self panedFixture.
	e moveAt: #( 1 2 ) toBoxAt: #(  ) index: 1.
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom'. '  b #add: #()'. '  Paned #newLeftToRight positionOfSlider:'.
			'    a #add: #()'. '  c #add:expand: #(''false'')' }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveToEndOfSameContainer [
	| e |
	e := self editor moveAt: #( 1 ) toBoxAt: #(  ) index: 3.
	self assertTree: e equals: {
			self rootRow.
			(self bRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2).
			(self aRow: 1) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveToFrontOfSameContainer [
	| e |
	e := self editor moveAt: #( 2 ) toBoxAt: #(  ) index: 1.
	self assertTree: e equals: {
			self rootRow.
			(self bRow: 1).
			(self aRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveUpAt [
	| e |
	e := self editor moveUpAt: #( 3 ).
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2).
			(self bRow: 1) }
]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveUpFirstChildFails [
	self should: [ self editor moveUpAt: #( 1 ) ] raise: Error

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveUpInsideNestedBox [
	| e |
	e := self editor moveUpAt: #( 3 2 ).
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self bRow: 1).
			(self boxRow: 1).
			(self dRow: 2).
			(self cRow: 2) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveUpRootFails [
	self should: [ self editor moveUpAt: #(  ) ] raise: Error

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveWholeNestedBox [
	| e |
	e := self editor moveAt: #( 3 ) toBoxAt: #(  ) index: 1.
	self assertTree: e equals: {
			self rootRow.
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2).
			(self aRow: 1).
			(self bRow: 1) }

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testMoveWidgetIntoAFreeGridCell [
	| e |
	e := DdLayoutEditor on: self mixedFixture.
	e moveAt: #( 1 ) toGridAt: #( 2 ) cell: 1 @ 2.
	self assert: e root children size equals: 1.
	self assert: (e nodeAt: #( 1 3 )) treeLabel equals: 'a [atPoint: 1 @ 2]'.
	self deny: (e source includesSubstring: 'add: a;')

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testMoveWithBadIndexFails [
	self
		should: [ self editor moveAt: #( 1 ) toBoxAt: #(  ) index: 9 ]
		raise: Error

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testMoveWithinAGridKeepsTheSpan [
	| e |
	e := DdLayoutEditor on: self mixedFixture.
	e moveAt: #( 2 2 ) toGridAt: #( 2 ) cell: 3 @ 1.
	self assert: (e nodeAt: #( 2 2 )) treeLabel equals: 'c [atPoint: 3 @ 1 span: 1 @ 2]'

]

{ #category : 'tests - paths' }
DdLayoutEditorTest >> testMovedPathForIntoAt [
	"Target shifts when removed node is earlier in an ancestor."
	self
		assert: (DdLayoutEditor movedPathFor: #( 1 ) into: #( 3 ) at: 1)
		equals: #( 2 1 ).
	self
		assert: (DdLayoutEditor movedPathFor: #( 1 ) into: #( 3 1 ) at: 2)
		equals: #( 2 1 2 ).
	self
		assert: (DdLayoutEditor movedPathFor: #( 3 1 ) into: #( 3 2 ) at: 1)
		equals: #( 3 1 1 )

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testMovingAWidgetOutOfAGridStillWorks [
	"The grid is only excluded as a target - it is not special as a source."
	| e |
	e := DdLayoutEditor on: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: (SpGridLayout new columnSpacing: 4; add: b atPoint: 1 @ 1; yourself);
		  yourself'.
	e moveAt: #( 2 1 ) toBoxAt: #(  ) index: 1.
	self assert: e root children size equals: 3.
	self assert: e root children first varName equals: 'b'.
	self assert: e root children first addSelector equals: #add:.
	self assert: e root children first constraintArguments isEmpty.
	self assert: e root children second varName equals: 'a'.
	self assert: (e root children at: 3) class equals: DdGridNode.
	self assert: (e root children at: 3) children isEmpty.
	self deny: (e source includesSubstring: 'atPoint:')

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testMovingAWidgetOutOfAnAbsoluteLayoutStillWorks [
	"The absolute layout is only excluded as a target - it is not special as a source."
	| e |
	e := DdLayoutEditor on: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: (DdAbsoluteLayout new add: b atPoint: 10 @ 10; yourself);
		  yourself'.
	e moveAt: #( 2 1 ) toBoxAt: #(  ) index: 1.
	self assert: e root children first varName equals: 'b'.
	self assert: e root children first addSelector equals: #add:.
	self assert: e root children first constraintArguments isEmpty.
	self assert: (e root children at: 3) class equals: DdAbsoluteNode.
	self assert: (e root children at: 3) children isEmpty.
	self deny: (e source includesSubstring: 'atPoint:')

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testMovingInsideAbsoluteKeepsTheExtent [
	| editor node |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		removeAll;
		add: a atPoint: 10 @ 20 extent: 120 @ 40;
		yourself'.
	editor moveAt: #( 1 ) toAbsoluteAt: #(  ) point: 50 @ 60.
	node := editor nodeAt: #( 1 ).
	self assert: node addMessage selector equals: #add:atPoint:extent:.
	self assert: (node constraintArguments collect: [ :each |
			each reject: [ :char | char isSeparator ] ])
		equals: #( '50@60' '120@40' )

]

{ #category : 'tests - scroll and overlay' }
DdLayoutEditorTest >> testMovingOutOfScrollIntoBoxBecomesAdd [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: b;
		add: (SpScrollableLayout new child: a; yourself);
		yourself'.
	editor moveAt: #( 2 1 ) toBoxAt: #(  ) index: 1.
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:.
	self assert: (editor nodeAt: #( 1 )) varName asString equals: 'a'.
	self assert: (editor nodeAt: #( 3 )) children isEmpty

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testMovingWithoutExtentStaysAtPointOnly [
	| editor node |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		removeAll;
		add: a atPoint: 10 @ 20;
		yourself'.
	editor moveAt: #( 1 ) toAbsoluteAt: #(  ) point: 50 @ 60.
	node := editor nodeAt: #( 1 ).
	self assert: node addMessage selector equals: #add:atPoint:

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testNewContainerAcceptsMoves [
	| e |
	e := DdLayoutEditor on: self fixture.
	e insertContainer: #verticalBox into: #(  ) at: 4.
	e moveAt: #( 1 ) toBoxAt: #( 4 ) index: 1.
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom spacing:'. '  b #add: #()'. '  Box #newLeftToRight'.
			'    c #add:width: #(''50'')'. '    d #add: #()'. '  Box #newTopToBottom spacing:'.
			'    a #add:expand: #(''false'')' }

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testNewContainersDoNotStretchByDefault [
	| e |
	e := DdLayoutEditor on: self fixture.
	e insertContainer: #verticalBox into: #(  ) at: 4.
	self assert: e root children last treeLabel equals: 'Vertical box (spacing: 4) [expand: false]'

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testNewGridAndPanedAreNotRigid [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		yourself'.
	editor addContainer: #grid near: #(  ).
	editor addContainer: #horizontalPaned near: #(  ).
	editor addContainer: #verticalBox near: #(  ).
	self assert: (editor nodeAt: #( 2 )) addMessage selector equals: #add:.
	self assert: (editor nodeAt: #( 3 )) addMessage selector equals: #add:.
	self assert: (editor nodeAt: #( 4 )) addMessage selector equals: #add:expand:.
	self assert: ((editor nodeAt: #( 2 )) propertyMessages collect: [ :each | each selector ]) first
		equals: #borderWidth:

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testOldConstraintsAreReplaced [
	| editor node |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a expand: false;
		yourself'.
	editor setBoxSizeAt: #( 1 ) size: 25.
	node := editor nodeAt: #( 1 ).
	self assert: node addMessage selector equals: #add:height:.
	self assert: node varName asString equals: 'a'

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testOverlayAlignmentRoundTrips [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpOverlayLayout new
		child: a;
		addOverlay: b;
		yourself'.
	self assert: ((editor nodeAt: #( 1 )) parent constraintPropertiesFor: (editor nodeAt: #( 1 ))) isEmpty.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #vAlign) equals: #center.
	editor setConstraints: { #vAlign -> #end. #hAlign -> #start } asDictionary at: #( 2 ).
	self assert: (editor nodeAt: #( 2 )) addMessage selector equals: #addOverlay:withConstraints:.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #vAlign) equals: #end.
	self assert: ((editor constraintValuesAt: #( 2 )) at: #hAlign) equals: #start.
	editor setConstraints: Dictionary new at: #( 2 ).
	self assert: (editor nodeAt: #( 2 )) addMessage selector equals: #addOverlay:

]

{ #category : 'tests - scroll and overlay' }
DdLayoutEditorTest >> testOverlayFirstChildIsMainTheRestAreOverlays [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpOverlayLayout new yourself; yourself);
		yourself'.
	editor insertWidget: 'a' into: #( 1 ) at: 1.
	editor insertWidget: 'b' into: #( 1 ) at: 2.
	self assert: (editor nodeAt: #( 1 1 )) addMessage selector equals: #child:.
	self assert: (editor nodeAt: #( 1 2 )) addMessage selector equals: #addOverlay:

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testPanedChildIsRefused [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpPanedLayout newTopToBottom
		add: a;
		add: b;
		yourself'.
	self should: [ editor setBoxSizeAt: #( 1 ) size: 25 ] raise: Error

]

{ #category : 'tests - paned' }
DdLayoutEditorTest >> testPanedFirstSecondBecomesAddOnEdit [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpPanedLayout newLeftToRight
		second: b;
		first: a;
		yourself'.
	editor set: (editor root layoutProperties first) to: 0.4 at: #(  ).
	self deny: (editor source includesSubstring: 'first:').
	self assert: ((editor source indexOfSubCollection: 'add: a') < (editor source indexOfSubCollection: 'add: b'))

]

{ #category : 'tests - paned' }
DdLayoutEditorTest >> testPanedFormatRoundTrip [
	| e |
	e := DdLayoutEditor on: self panedFixture.
	self
		assert: (self linesOf: (DdLayoutEditor on: e source))
		equals: (self linesOf: e)

]

{ #category : 'tests - paned' }
DdLayoutEditorTest >> testPanedRejectsThirdChild [
	self
		should: [
				(DdLayoutEditor on: self panedFixture)
					moveAt: #( 2 )
					toBoxAt: #( 1 )
					index: 1 ]
		raise: Error.
	self
		should: [
			(DdLayoutEditor on: self panedFixture)
				insertWidget: 'e'
				into: #( 1 )
				at: 1 ]
		raise: Error

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testPanedSliderTakesAFractionOrPixels [
	| editor slider |
	editor := self editorOn: 'defaultLayout
	^ SpPanedLayout newLeftToRight
		add: a;
		add: b;
		yourself'.
	slider := self property: #positionOfSlider: of: editor root.
	editor set: slider to: 0.25 at: #(  ).
	self assert: (editor valueOf: slider at: #(  )) equals: 0.25.
	editor set: slider to: 200 at: #(  ).
	self assert: (editor valueOf: slider at: #(  )) equals: 200.
	self should: [ editor set: slider to: 0 at: #(  ) ] raise: Error.
	self should: [ editor set: slider to: 2.5 at: #(  ) ] raise: Error

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testPlacedAtEndWithAFixedSizeUsesAConstraintsBlock [
	| editor values |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newLeftToRight
		addLast: ok;
		yourself'.
	editor setConstraints: { #atEnd -> true. #width -> 80 } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #addLast:withConstraints:.
	values := editor constraintValuesAt: #( 1 ).
	self assert: (values at: #width) equals: 80.
	self assert: (values at: #atEnd)

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testReadingEveryBoxForm [
	self assert: ((self valuesFor: 'add: a') at: #expand) equals: true.
	self assert: ((self valuesFor: 'add: a expand: false') at: #expand) equals: false.
	self assert: ((self valuesFor: 'add: a expand: true fill: false padding: 3') at: #padding) equals: 3.
	self assert: ((self valuesFor: 'add: a height: 30') at: #height) equals: 30.
	self assert: ((self valuesFor: 'add: a height: 30') at: #expand) equals: false.
	self assert: ((self valuesFor: 'add: a withConstraints: [ :c | c padding: 5; fill: false ]') at: #padding) equals: 5.
	self assert: ((self valuesFor: 'add: a withConstraints: [ :c | c height: 12. c fill: false ]') at: #height) equals: 12

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testRemoveAt [
	"Remove widget."
	| e |
	e := self editor removeAt: #( 2 ).
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self boxRow: 1).
			(self cRow: 2).
			(self dRow: 2) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testRemoveNestedBox [
	| e |
	e := self editor removeAt: #( 3 ).
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self bRow: 1) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testRemoveNestedWidget [
	| e |
	e := self editor removeAt: #( 3 1 ).
	self assertTree: e equals: {
			self rootRow.
			(self aRow: 1).
			(self bRow: 1).
			(self boxRow: 1).
			(self dRow: 2) }

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testRemoveRootFails [
	self should: [ self editor removeAt: #(  ) ] raise: Error

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testRemovingTheLastPropertyOfAnEmptyContainerKeepsItParseable [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpBoxLayout newLeftToRight spacing: 4; yourself);
		yourself'.
	editor set: (self property: #spacing: of: (editor nodeAt: #( 1 ))) to: nil at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) class equals: DdBoxNode.
	self assert: (editor nodeAt: #( 1 )) propertyMessages isEmpty

]

{ #category : 'tests - absolute' }
DdLayoutEditorTest >> testRemovingTheLastWidgetKeepsItReparseable [
	"Regression for the cascade-collapses-to-one-message bug: after the only widget is removed, the
	node must still parse as DdAbsoluteNode, not fall back to DdOpaqueNode."
	| e |
	e := DdLayoutEditor on: 'defaultLayout
	^ DdAbsoluteLayout new
		  add: b atPoint: 10 @ 10;
		  yourself'.
	e removeAt: #( 1 ).
	self assert: e root class equals: DdAbsoluteNode.
	self assert: e root children isEmpty

]

{ #category : 'tests - scroll and overlay' }
DdLayoutEditorTest >> testRemovingTheOnlyScrollChildKeepsItParseable [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpScrollableLayout new child: a; yourself);
		yourself'.
	editor removeAt: #( 1 1 ).
	self assert: (editor nodeAt: #( 1 )) class equals: DdScrollNode.
	self assert: (editor nodeAt: #( 1 )) children isEmpty

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testResizingTheFirstChildKeepsTheLayoutParseable [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		add: b;
		yourself'.
	editor setBoxSizeAt: #( 1 ) size: 40.
	self assert: (editor source includesSubstring: 'SpBoxLayout newTopToBottom').
	self deny: (editor source includesSubstring: 'layout add:').
	self assert: editor root children size equals: 2

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testResizingTheFirstMessageOfTheCascadeKeepsTheLayoutParseable [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		add: a atPoint: 10 @ 20;
		add: b atPoint: 70 @ 20;
		yourself'.
	editor setAbsoluteBoundsAt: #( 1 ) position: 10 @ 20 extent: 50 @ 30.
	self deny: (editor source includesSubstring: 'layout add:').
	self assert: editor root children size equals: 2

]

{ #category : 'tests - scroll and overlay' }
DdLayoutEditorTest >> testScrollAndOverlayCannotBeAddedEmpty [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		yourself'.
	self should: [ editor addContainer: #scroll near: #(  ) ] raise: Error.
	self should: [ editor addContainer: #overlay near: #(  ) ] raise: Error.
	self assert: editor root children size equals: 1

]

{ #category : 'tests - scroll and overlay' }
DdLayoutEditorTest >> testScrollTakesOnlyOneChild [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: (SpScrollableLayout new yourself; yourself);
		yourself'.
	editor insertWidget: 'a' into: #( 1 ) at: 1.
	self assert: (editor nodeAt: #( 1 1 )) addMessage selector equals: #child:.
	self should: [ editor insertWidget: 'b' into: #( 1 ) at: 2 ] raise: Error

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSetBoundsOutsideAbsoluteIsRefused [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		yourself'.
	self
		should: [ editor setAbsoluteBoundsAt: #( 1 ) position: 0 @ 0 extent: 10 @ 10 ]
		raise: Error

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSetBoundsReplacesExistingExtent [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		removeAll;
		add: a atPoint: 10 @ 20 extent: 50 @ 50;
		add: b atPoint: 70 @ 20;
		yourself'.
	editor setAbsoluteBoundsAt: #( 1 ) position: 10 @ 20 extent: 120 @ 40.
	self assert: ((editor nodeAt: #( 1 )) constraintArguments collect: [ :each |
			each reject: [ :char | char isSeparator ] ])
		equals: #( '10@20' '120@40' ).
	self assert: (editor nodeAt: #( 2 )) varName asString equals: 'b'.
	self assert: (editor root children size) equals: 2

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSetBoundsRewritesAtPointIntoAtPointExtent [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ DdAbsoluteLayout new
		removeAll;
		add: a atPoint: 10 @ 20;
		yourself'.
	editor setAbsoluteBoundsAt: #( 1 ) position: 15 @ 25 extent: 80 @ 30.
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:atPoint:extent:.
	self assert: (editor nodeAt: #( 1 )) varName asString equals: 'a'.
	self assert: ((editor nodeAt: #( 1 )) constraintArguments collect: [ :each |
			each reject: [ :char | char isSeparator ] ])
		equals: #( '15@25' '80@30' )

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSetGridCellAtPositionSpan [
	"Set grid cell writes the span."
	| editor node |
	editor := self editorOn: 'defaultLayout
	^ SpGridLayout new
		add: a atPoint: 1 @ 1;
		add: b atPoint: 1 @ 2;
		yourself'.
	editor setGridCellAt: #( 1 ) position: 1 @ 1 span: 2 @ 1.
	node := editor nodeAt: #( 1 ).
	self assert: node gridPosition equals: 1 @ 1.
	self assert: node gridSpan equals: 2 @ 1.
	self assert: editor root children size equals: 2

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSetGridCellOverAnotherWidgetIsRefused [
	self should: [ self twoInARow setGridCellAt: #( 1 ) position: 1 @ 1 span: 2 @ 1 ] raise: Error

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testSettingANewNumberGoesBeforeTheChildren [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		yourself'.
	editor set: (self property: #spacing: of: editor root) to: 4 at: #(  ).
	self assert: editor root cascade messages first selector equals: #spacing:.
	self assert: editor root children size equals: 1

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testSettingANumberReplacesItInPlace [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		borderWidth: 2;
		spacing: 6;
		add: a;
		yourself'.
	editor set: (self property: #spacing: of: editor root) to: 12 at: #(  ).
	self assert: (editor root propertyMessages collect: [ :each | each selector ]) asArray
		equals: #( #borderWidth: #spacing: ).
	self assert: (editor valueOf: (self property: #spacing: of: editor root) at: #(  )) equals: 12.
	self assert: editor root children size equals: 1

]

{ #category : 'tests - paths' }
DdLayoutEditorTest >> testShiftedTargetPathAfterRemoving [
	"Shifted target path."
	self assert: (DdLayoutEditor shiftedTargetPath: #( 3 ) afterRemoving: #( 1 )) equals: #( 2 ).
	self assert: (DdLayoutEditor shiftedTargetPath: #( 3 1 ) afterRemoving: #( 1 )) equals: #( 2 1 ).
	self assert: (DdLayoutEditor shiftedTargetPath: #( 1 ) afterRemoving: #( 3 )) equals: #( 1 ).
	self assert: (DdLayoutEditor shiftedTargetPath: #(  ) afterRemoving: #( 2 )) equals: #(  ).
	self assert: (DdLayoutEditor shiftedTargetPath: #( 3 2 ) afterRemoving: #( 3 1 )) equals: #( 3 1 )

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSliderOnNonPanedIsRefused [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom add: a; yourself'.
	self should: [ editor setPanedSliderAt: #(  ) position: 0.5 ] raise: Error

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSliderPositionIsAdded [
	| editor paned |
	editor := self editorOn: 'defaultLayout
	^ SpPanedLayout newLeftToRight
		add: a;
		add: b;
		yourself'.
	editor setPanedSliderAt: #(  ) position: 0.3.
	paned := editor root.
	self assert: (paned propertyMessages collect: [ :each | each selector ]) asArray
		equals: #( #positionOfSlider: ).
	self assert: paned propertyMessages first arguments first value equals: 0.3.
	self assert: paned children size equals: 2

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testSliderPositionIsReplacedNotDuplicated [
	| editor paned |
	editor := self editorOn: 'defaultLayout
	^ SpPanedLayout newLeftToRight
		positionOfSlider: 0.5;
		add: a;
		add: b;
		yourself'.
	editor setPanedSliderAt: #(  ) position: 0.7.
	paned := editor root.
	self assert: paned propertyMessages size equals: 1.
	self assert: paned propertyMessages first arguments first value equals: 0.7

]

{ #category : 'tests - editing' }
DdLayoutEditorTest >> testSource [
	"Move on reconstructed source actually takes effect."
"Reproduces the reported bug directly: on reconstructed source, moveDownAt: must really change
what source/reparse serialise, not just the in-memory model built once at load time."

	| e |
	e := DdLayoutEditor on:
		     'defaultLayout
		| tmp2 tmp4 |
		tmp2 := SpBoxLayout newTopToBottom.
		tmp2
		spacing: 10;
		add: a expand: false;
		add: b.
		tmp4 := SpBoxLayout newLeftToRight.
		tmp4
		add: c width: 50;
		add: d.
		tmp2 add: tmp4 yourself.
		^ tmp2 yourself'.
	e moveDownAt: #( 1 ).
	self assert: (e source indexOfSubCollection: 'add: b')
		< (e source indexOfSubCollection: 'add: a').
	self
		assert: (DdLayoutEditor on: e source) root children first varName
		equals: 'b'

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testSwapGridCellsWith [
	"Swap grid cells keeps each own span."
	"In the fixture, b starts at 1@1 (default span) and c starts at 2@1 span 1@2.
	Swapping exchanges their positions but each keeps its own span."
	| e |
	e := DdLayoutEditor on: self mixedFixture.
	e swapGridCells: #( 2 1 ) with: #( 2 2 ).
	self assert: (e nodeAt: #( 2 1 )) treeLabel equals: 'b [atPoint: 2 @ 1]'.
	self assert: (e nodeAt: #( 2 2 )) treeLabel equals: 'c [atPoint: 1 @ 1 span: 1 @ 2]'

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testSwapRefusesANonGridWidget [
	self
		should: [ (DdLayoutEditor on: self mixedFixture) swapGridCells: #( 1 ) with: #( 2 1 ) ]
		raise: Error

]

{ #category : 'tests - paths' }
DdLayoutEditorTest >> testTargetStaysWhenRemovedNodeIsNotEarlier [
	self
		assert: (DdLayoutEditor movedPathFor: #( 3 ) into: #(  ) at: 1)
		equals: #( 1 ).
	self
		assert: (DdLayoutEditor movedPathFor: #( 1 ) into: #(  ) at: 3)
		equals: #( 3 ).
	self
		assert: (DdLayoutEditor movedPathFor: #( 3 2 ) into: #(  ) at: 1)
		equals: #( 1 ).
	self
		assert: (DdLayoutEditor movedPathFor: #( 2 ) into: #( 1 ) at: 1)
		equals: #( 1 1 )

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testTreeString [
	"Move and move back restores tree."
	"Two full editing rounds, each starting from the compiled code of the previous one."

	| presenter |
	(DdLayoutEditor forClass: self presenterClass)
		moveAt: #( 2 ) toBoxAt: #( 3 ) index: 1;
		applyTo: self presenterClass.
		(DdLayoutEditor forClass: self presenterClass)
		moveAt: #( 2 1 ) toBoxAt: #(  ) index: 2;
		applyTo: self presenterClass.
	self
		assert: self currentTreeLines
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  b #add: #()'. '  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }.
	presenter := self buildPresenter.
	self assertAdaptersBuilt: #( 'a' 'b' 'c' 'd' ) in: presenter

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testTurningPlacedAtEndOffWritesTheRecommendedAdd [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newLeftToRight
		addLast: ok expand: false;
		yourself'.
	editor setConstraints: { #atEnd -> true. #expand -> false. #padding -> 2 } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #addLast:expand:fill:padding:.
	editor setConstraints: { #atEnd -> false. #expand -> false } asDictionary at: #( 1 ).
	self assert: (editor nodeAt: #( 1 )) addMessage selector equals: #add:expand:

]

{ #category : 'tests - apply' }
DdLayoutEditorTest >> testUnattachedWidgetHasNoAdapter [
	"Characterisation test: the other tests rely on this to detect a widget lost from the layout."

	| presenter |
	presenter := self buildPresenter.
	self assertAdaptersBuilt: #( 'a' 'b' 'c' 'd' ) in: presenter.
	self assert: (presenter instVarNamed: 'e') adapter isNil

]

{ #category : 'tests - properties' }
DdLayoutEditorTest >> testValueOfAt [
	"Reading values."
	| editor box |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		spacing: 6;
		add: a;
		yourself'.
	box := editor root.
	self assert: (editor valueOf: (self property: #spacing: of: box) at: #(  )) equals: 6.
	self assert: (editor valueOf: (self property: #borderWidth: of: box) at: #(  )) isNil.
	self assert: (editor valueOf: (self property: #beHomogeneous of: box) at: #(  )) equals: false

]

{ #category : 'tests - resizing' }
DdLayoutEditorTest >> testVerticalBoxGetsHeight [
	| editor node |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		add: b;
		yourself'.
	editor setBoxSizeAt: #( 1 ) size: 40.
	node := editor nodeAt: #( 1 ).
	self assert: node addMessage selector equals: #add:height:.
	self assert: (self argumentsOf: node) equals: #( '40' ).
	self assert: (editor nodeAt: #( 2 )) addMessage selector equals: #add:

]

{ #category : 'tests - scroll and overlay' }
DdLayoutEditorTest >> testWrapAtIn [
	"Wrap in scroll makes the node its child."
	| editor scroll |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		add: b;
		yourself'.
	editor wrapAt: #( 1 ) in: #scroll.
	scroll := editor nodeAt: #( 1 ).
	self assert: scroll class equals: DdScrollNode.
	self assert: scroll children size equals: 1.
	self assert: scroll children first addMessage selector equals: #child:.
	self assert: scroll children first varName asString equals: 'a'.
	self assert: (editor nodeAt: #( 2 )) varName asString equals: 'b'

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testWrapChildOfFullPaned [
	| e |
	e := DdLayoutEditor on: self panedFixture.
	e wrapAt: #( 1 1 ) in: #verticalBox.
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom'. '  Paned #newLeftToRight positionOfSlider:'.
			'    Box #newTopToBottom spacing:'.
			'      a #add: #()'. '    b #add: #()'. '  c #add:expand: #(''false'')' }

]

{ #category : 'tests - scroll and overlay' }
DdLayoutEditorTest >> testWrapInOverlayMakesTheNodeItsMainChild [
	| editor overlay |
	editor := self editorOn: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		add: a;
		yourself'.
	editor wrapAt: #( 1 ) in: #overlay.
	overlay := editor nodeAt: #( 1 ).
	self assert: overlay class equals: DdOverlayNode.
	self assert: overlay children first addMessage selector equals: #child:

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testWrapMovesParentConstraintsToContainer [
	| e |
	e := DdLayoutEditor on: self fixture.
	e wrapAt: #( 1 ) in: #verticalBox.
	self
		assert: (e nodeAt: #( 1 )) treeLabel
		equals: 'Vertical box (spacing: 4) [expand: false]'.
	self assert: (e nodeAt: #( 1 1 )) treeLabel equals: 'a'

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testWrapRootFails [
	self
		should: [
		(DdLayoutEditor on: self fixture) wrapAt: #(  ) in: #verticalBox ]
		raise: Error

]

{ #category : 'tests - containers' }
DdLayoutEditorTest >> testWrapWidget [
	| e path |
	e := DdLayoutEditor on: self fixture.
	path := e wrapAt: #( 2 ) in: #verticalBox.
	self assert: path equals: #( 2 ).
	self
		assert: (self linesOf: e)
		equals:
			{ 'Box #newTopToBottom spacing:'. '  a #add:expand: #(''false'')'.
			'  Box #newTopToBottom spacing:'. '    b #add: #()'.
			'  Box #newLeftToRight'. '    c #add:width: #(''50'')'.
			'    d #add: #()' }

]

{ #category : 'tests - grid' }
DdLayoutEditorTest >> testWrapWidgetIntoGridPutsItInTheFirstCell [
	| e |
	e := DdLayoutEditor on: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: b expand: false;
		  yourself'.
	e wrapAt: #( 2 ) in: #grid.
	self
		assert: (e nodeAt: #( 2 )) treeLabel
		equals: 'Grid (borderWidth: 0, columnSpacing: 4, rowSpacing: 4) [expand: false]'.
	self assert: (e nodeAt: #( 2 1 )) treeLabel equals: 'b [atPoint: 1 @ 1]'

]

{ #category : 'tests - constraints' }
DdLayoutEditorTest >> testWritingPicksTheShortestForm [
	self assert: (self selectorAfterSetting: Dictionary new) equals: #add:.
	self assert: (self selectorAfterSetting: { #expand -> false } asDictionary) equals: #add:expand:.
	self assert: (self selectorAfterSetting: { #padding -> 4 } asDictionary) equals: #add:expand:fill:padding:.
	self assert: (self selectorAfterSetting: { #height -> 40 } asDictionary) equals: #add:height:.
	self assert: (self selectorAfterSetting: { #height -> 40. #padding -> 2 } asDictionary)
		equals: #add:withConstraints:

]

{ #category : 'private' }
DdLayoutEditorTest >> twoColumnGrid [
	^ self editorOn: 'defaultLayout
	^ SpGridLayout new
		beColumnNotHomogeneous;
		add: label atPoint: 1 @ 1;
		add: input atPoint: 2 @ 1;
		yourself'

]

{ #category : 'private' }
DdLayoutEditorTest >> valuesFor: anAddLine [
	^ (self boxWith: anAddLine) constraintValuesAt: #( 1 )

]
