Class {
	#name : 'DdGridCellGeometryTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'private' }
DdGridCellGeometryTest >> cellAt: aPoint [
	^ self threeColumnGeometry cellAt: aPoint in: (0 @ 0 corner: 320 @ 90)

]

{ #category : 'private' }
DdGridCellGeometryTest >> spanAfterRightEdgeAt: anX [
	^ (self threeColumnGeometry
		cellsFor: (0 @ 0 corner: anX @ 40)
		handle: #right
		position: 1 @ 1
		span: 1 @ 1) second

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testCellAtIn [
	"Ghost is one cell everywhere."
	self assert: (self cellAt: 50 @ 20) equals: { 1 @ 1. (0 @ 0 corner: 100 @ 40) }.
	self assert: (self cellAt: 2 @ 2) equals: { 1 @ 1. (0 @ 0 corner: 100 @ 40) }.
	self assert: (self cellAt: 104 @ 20) first equals: 1 @ 1.
	self assert: (self cellAt: 106 @ 20) equals: { 2 @ 1. (110 @ 0 corner: 210 @ 40) }.
	self assert: (self cellAt: 150 @ 70) equals: { 2 @ 3. (110 @ 50 corner: 210 @ 90) }

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testCellsForHandlePositionSpan [
	"Dragging past the last column adds one."
	"Column 4 would start at 330 and be 100 wide: its middle is 380."
	self assert: (self spanAfterRightEdgeAt: 379) equals: 3 @ 1.
	self assert: (self spanAfterRightEdgeAt: 381) equals: 4 @ 1

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testFarEdgesMeanANewColumnOrRow [
	self assert: (self cellAt: 315 @ 20) equals: { 4 @ 1. (314 @ 0 corner: 320 @ 40) }.
	self assert: (self cellAt: 50 @ 85) equals: { 1 @ 4. (0 @ 84 corner: 100 @ 90) }

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testGeometryIsReadFromALiveSpecGrid [
	"Two buttons, 10px apart, no border: the cells are where Spec itself puts them."
	| presenter morph geometry |
	presenter := SpPresenter new.
	presenter layout: (SpGridLayout new
		borderWidth: 0;
		columnSpacing: 10;
		add: presenter newButton atPoint: 1 @ 1;
		add: presenter newButton atPoint: 2 @ 1;
		yourself).
	morph := presenter build.
	morph bounds: (0 @ 0 extent: 210 @ 50).
	morph fullBounds.
	geometry := DdGridCellGeometry fromGridMorph: morph.
	self assert: geometry notNil.
	self assert: geometry columnCount equals: 2.
	self assert: geometry rowCount equals: 1.
	self assert: (geometry startOf: 1 horizontal: true) equals: morph layoutBounds left.
	self
		assert: (geometry startOf: 2 horizontal: true) - (geometry startOf: 1 horizontal: true)
		equals: (geometry sizeOf: 1 horizontal: true) + 10.
	self assert: (geometry startOf: 2 horizontal: true) equals: morph submorphs second left

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testLeftEdgeMovesTheCellAndKeepsTheRightOne [
	| result |
	result := self threeColumnGeometry
		cellsFor: (100 @ 0 corner: 320 @ 40)
		handle: #left
		position: 3 @ 1
		span: 1 @ 1.
	self assert: result first equals: 2 @ 1.
	self assert: result second equals: 2 @ 1

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testRectangleForSpan [
	"Rectangle covers the cells including new ones."
	self assert: (self threeColumnGeometry rectangleFor: 2 @ 1 span: 2 @ 1) equals: (110 @ 0 corner: 320 @ 40).
	self assert: (self threeColumnGeometry rectangleFor: 3 @ 3 span: 2 @ 1) equals: (220 @ 50 corner: 430 @ 90).
	"A zero-height row still shows as a thin strip."
	self assert: (self threeColumnGeometry rectangleFor: 1 @ 2 span: 1 @ 1) equals: (0 @ 45 corner: 100 @ 49)

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testRightEdgeSnapsToTheMiddleOfColumns [
	self assert: (self spanAfterRightEdgeAt: 100) equals: 1 @ 1.
	self assert: (self spanAfterRightEdgeAt: 159) equals: 1 @ 1.
	self assert: (self spanAfterRightEdgeAt: 161) equals: 2 @ 1.
	self assert: (self spanAfterRightEdgeAt: 300) equals: 3 @ 1

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testShrinkingNeverGoesBelowOneCell [
	| result |
	result := self threeColumnGeometry
		cellsFor: (0 @ 0 corner: 5 @ 40)
		handle: #right
		position: 1 @ 1
		span: 3 @ 1.
	self assert: result second equals: 1 @ 1.
	result := self threeColumnGeometry
		cellsFor: (300 @ 0 corner: 320 @ 40)
		handle: #left
		position: 1 @ 1
		span: 3 @ 1.
	self assert: result first equals: 3 @ 1.
	self assert: result second equals: 1 @ 1

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testZeroHeightRowIsCrossedAsSoonAsItsLineIsPassed [
	"Row 2 has no height, its middle is its start (45): passing it takes it in."
	| bottomAt |
	bottomAt := [ :y |
		(self threeColumnGeometry
			cellsFor: (0 @ 0 corner: 100 @ y)
			handle: #bottom
			position: 1 @ 1
			span: 1 @ 1) second ].
	self assert: (bottomAt value: 44) equals: 1 @ 1.
	self assert: (bottomAt value: 46) equals: 1 @ 2.
	self assert: (bottomAt value: 71) equals: 1 @ 3

]

{ #category : 'tests' }
DdGridCellGeometryTest >> testZeroHeightRowShowsAsAStrip [
	self assert: (self cellAt: 50 @ 46) equals: { 1 @ 2. (0 @ 45 corner: 100 @ 49) }

]
