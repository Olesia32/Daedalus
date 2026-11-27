Class {
	#name : 'DdGridNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdGridNodeTest >> testChildBlockingSpanIgnoring [
	"Blocking child is found."
	| editor grid a |
	editor := self editorOn: 'defaultLayout
	^ SpGridLayout new
		add: a atPoint: 1 @ 1;
		add: b atPoint: 3 @ 1 span: 1 @ 2;
		yourself'.
	grid := editor root.
	a := editor nodeAt: #( 1 ).
	self assert: (grid childBlocking: 1 @ 1 span: 2 @ 1 ignoring: a) isNil.
	self assert: (grid childBlocking: 1 @ 1 span: 3 @ 1 ignoring: a) == (editor nodeAt: #( 2 )).
	self assert: (grid childBlocking: 2 @ 2 span: 2 @ 1 ignoring: a) == (editor nodeAt: #( 2 )).
	self assert: (grid childBlocking: 1 @ 2 span: 2 @ 5 ignoring: a) isNil

]

{ #category : 'tests' }
DdGridNodeTest >> testGridCellWrittenAsConstraintsBlock [
	| root |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpGridLayout new
		add: a withConstraints: [ :constraints | constraints position: 2 @ 1; span: 1 @ 3 ];
		add: b atPoint: 1 @ 1;
		yourself'.
	self assert: root children first gridPosition equals: 2 @ 1.
	self assert: root children first gridSpan equals: 1 @ 3.
	self assert: root children last gridPosition equals: 1 @ 1

]

{ #category : 'tests' }
DdGridNodeTest >> testGridChildGetsAllEightHandles [
	self
		assert: (self handlesOfFirstChildIn: 'defaultLayout
	^ SpGridLayout new add: a atPoint: 1 @ 1; yourself')
		equals: DdResizeHandles allHandleNames

]

{ #category : 'tests' }
DdGridNodeTest >> testGridChildrenHaveNoUpAndDown [
	| e |
	e := DdLayoutEditor on: self mixedFixture.
	self deny: (e nodeAt: #( 2 1 )) canMoveUp.
	self deny: (e nodeAt: #( 2 1 )) canMoveDown.
	self deny: (e nodeAt: #( 2 2 )) canMoveUp.
	self assert: (e nodeAt: #( 1 )) canMoveDown

]

{ #category : 'tests' }
DdGridNodeTest >> testGridPositionAndSpanOfNodes [
	| e |
	e := DdLayoutEditor on: self mixedFixture.
	self assert: (e nodeAt: #( 2 2 )) gridPosition equals: 2 @ 1.
	self assert: (e nodeAt: #( 2 2 )) gridSpan equals: 1 @ 2.
	self assert: (e nodeAt: #( 2 1 )) gridSpan equals: 1 @ 1.
	self assert: (e nodeAt: #( 1 )) gridPosition isNil

]

{ #category : 'tests' }
DdGridNodeTest >> testHomogeneousRowsAllHaveHeight [
	| editor |
	editor := self editorOn: 'defaultLayout
	^ SpGridLayout new
		beRowHomogeneous;
		add: a atPoint: 1 @ 1;
		yourself'.
	self assert: editor root isRowHomogeneous.
	self assert: (editor root rowsWithoutOwnHeightIn: 1 @ 1 span: 1 @ 3 ignoring: (editor nodeAt: #( 1 ))) isEmpty

]

{ #category : 'tests' }
DdGridNodeTest >> testRowsWithoutOwnHeightInSpanIgnoring [
	"Rows without own height."
	| editor grid a |
	editor := self editorOn: 'defaultLayout
	^ SpGridLayout new
		add: a atPoint: 1 @ 1;
		add: b atPoint: 2 @ 2;
		add: c atPoint: 2 @ 3 span: 1 @ 2;
		yourself'.
	grid := editor root.
	a := editor nodeAt: #( 1 ).
	self assert: (grid rowsWithoutOwnHeightIn: 1 @ 1 span: 1 @ 1 ignoring: a) isEmpty.
	"Row 1 only has a itself, row 2 has b; rows 3 and 4 only a spanning c."
	self assert: (grid rowsWithoutOwnHeightIn: 1 @ 1 span: 1 @ 4 ignoring: a) asArray equals: #( 1 3 4 )

]
