Class {
	#name : 'DdDropTargetFinderTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'fixtures' }
DdDropTargetFinderTest >> absoluteFinder [
	| rects |
	rects := self absoluteRects.
	^ DdDropTargetFinder root: self absoluteModel rectangles: [ :path | rects at: path ifAbsent: [ nil ] ]

]

{ #category : 'fixtures' }
DdDropTargetFinderTest >> absoluteModel [
	^ DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: (DdAbsoluteLayout new
				   add: b atPoint: 10 @ 10;
				   yourself);
		  yourself'

]

{ #category : 'fixtures' }
DdDropTargetFinderTest >> absoluteRects [
	"The absolute layout's own morph sits at 20@30 in world coordinates - not at the origin - so a
	test against it also exercises the world-to-local translation, not just a coincidental 0@0 case."
	| rects |
	rects := Dictionary new.
	rects at: #(  ) put: (0 @ 0 corner: 240 @ 200).
	rects at: #( 1 ) put: (20 @ 30 corner: 220 @ 180).
	rects at: #( 1 1 ) put: (30 @ 40 corner: 110 @ 65).
	^ rects

]

{ #category : 'fixtures' }
DdDropTargetFinderTest >> finder [
	| rects |
	rects := self rectangles.
	^ DdDropTargetFinder
		  root: self model
		  rectangles: [ :path | rects at: path ifAbsent: [ nil ] ]

]

{ #category : 'fixtures' }
DdDropTargetFinderTest >> gridFinder [
	| rectangles |
	rectangles := Dictionary new.
	rectangles at: #(  ) put: (0 @ 0 corner: 200 @ 200).
	rectangles at: #( 1 ) put: (0 @ 0 corner: 200 @ 40).
	rectangles at: #( 2 ) put: (0 @ 50 corner: 200 @ 150).
	rectangles at: #( 2 1 ) put: (0 @ 50 corner: 100 @ 150).
	rectangles at: #( 2 2 ) put: (100 @ 50 corner: 200 @ 150).
	^ DdDropTargetFinder root: self gridModel rectangles: [ :path | rectangles at: path ifAbsent: [ nil ] ]

]

{ #category : 'fixtures' }
DdDropTargetFinderTest >> gridModel [
	^ DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpBoxLayout newTopToBottom
		  add: a;
		  add: (SpGridLayout new
				   columnSpacing: 4;
				   add: b atPoint: 1 @ 1;
				   add: c atPoint: 2 @ 1;
				   yourself);
		  yourself'

]

{ #category : 'fixtures' }
DdDropTargetFinderTest >> model [
	^ DdLayoutParser new parseMethodSource:
		  'defaultLayout
		^ SpBoxLayout newTopToBottom
		add: a;
		add: b;
		add: (SpBoxLayout newLeftToRight
		add: c;
		add: d;
		yourself);
		yourself'

]

{ #category : 'fixtures' }
DdDropTargetFinderTest >> rectangles [
	| rects |
	rects := Dictionary new.
	rects at: #(  ) put: (0 @ 0 corner: 200 @ 210).
	rects at: #( 1 ) put: (0 @ 0 corner: 200 @ 40).
	rects at: #( 2 ) put: (0 @ 50 corner: 200 @ 90).
	rects at: #( 3 ) put: (0 @ 100 corner: 200 @ 200).
	rects at: #( 3 1 ) put: (0 @ 100 corner: 60 @ 200).
	rects at: #( 3 2 ) put: (70 @ 100 corner: 200 @ 200).
	^ rects

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testAbsoluteLayoutCannotBeDroppedIntoItself [
	| target |
	target := self absoluteFinder targetAt: 70 @ 90 dragging: #( 1 ).
	self assert: target containerPath equals: #(  )

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testCannotDropAContainerIntoItself [

	| target |
	target := self finder targetAt: 30 @ 150 dragging: #( 3 ).
	self assert: target containerPath equals: #(  ).
	self assert: target index equals: 3.
	self assert: target isNoOp

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testChildCanMoveToAFreeCellOfItsOwnGrid [
	| target |
	target := self gridFinder targetAt: 150 @ 145 dragging: #( 2 1 ).
	self assert: target cell equals: 2 @ 2.
	self deny: target isNoOp

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testDeepestContainerWins [
	| target |
	target := self finder targetAt: 150 @ 150 dragging: nil.
	self assert: target containerPath equals: #( 3 ).
	self assert: target index equals: 3

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testDraggedNodeDoesNotCountAndNoOpIsDetected [
	| target |
	target := self finder targetAt: 100 @ 45 dragging: #( 1 ).
	self assert: target containerPath equals: #(  ).
	self assert: target index equals: 1.
	self assert: target isNoOp

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testDroppingAChildOnItsOwnCellChangesNothing [
	self assert: (self gridFinder targetAt: 50 @ 80 dragging: #( 2 1 )) isNoOp

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testFinderUsesTheRealCellsLeftOfTheWidgets [
	"The only widget sits in column 2: the old estimate had no measure for column 1 and stretched
	the ghost over the whole grid."
	| root finder target |
	root := DdLayoutParser new parseMethodSource: 'defaultLayout
	^ SpGridLayout new
		add: a atPoint: 2 @ 1;
		add: b atPoint: 3 @ 3;
		yourself'.
	finder := DdDropTargetFinder
		root: root
		rectangles: [ :path |
			path = #(  ) ifTrue: [ 0 @ 0 corner: 320 @ 90 ] ifFalse: [
				path = #( 1 )
					ifTrue: [ 110 @ 0 corner: 210 @ 40 ]
					ifFalse: [ 220 @ 50 corner: 320 @ 90 ] ] ].
	finder gridGeometryAt: [ :path | self threeColumnGeometry ].
	target := finder targetAt: 50 @ 20 dragging: #( 2 ).
	self assert: target cell equals: 1 @ 1.
	self assert: target indicator equals: (0 @ 0 corner: 100 @ 40).
	target := finder targetAt: 50 @ 20 dragging: nil.
	self assert: target indicator equals: (0 @ 0 corner: 100 @ 40)

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testFullPanedIsSkipped [

	| model rects finder target |
	model := DdLayoutParser new parseMethodSource:
		         'defaultLayout
		^ SpBoxLayout newTopToBottom
		add: (SpPanedLayout newLeftToRight
		add: a;
		add: b;
		yourself);
		add: c;
		yourself'.
	rects := Dictionary new.
	rects at: #(  ) put: (0 @ 0 corner: 200 @ 200).
	rects at: #( 1 ) put: (0 @ 0 corner: 200 @ 100).
	rects at: #( 1 1 ) put: (0 @ 0 corner: 100 @ 100).
	rects at: #( 1 2 ) put: (100 @ 0 corner: 200 @ 100).
	rects at: #( 2 ) put: (0 @ 110 corner: 200 @ 150).
	finder := DdDropTargetFinder
		          root: model
		          rectangles: [ :path | rects at: path ifAbsent: [ nil ] ].
	target := finder targetAt: 50 @ 50 dragging: #( 2 ).
	self assert: target containerPath equals: #(  )

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testNothingOutsideTheCanvas [
	self assert: (self finder targetAt: 500 @ 500 dragging: nil) isNil

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testOccupiedCellFromOutsideTheGridIsRefused [
	| target |
	target := self gridFinder targetAt: 50 @ 80 dragging: nil.
	self assert: target isCellTarget.
	self assert: target containerPath equals: #( 2 ).
	self assert: target cell equals: 1 @ 1.
	self deny: target isSwap.
	self assert: target isNoOp

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testOccupiedCellFromTheSameGridOffersASwap [
	| target |
	target := self gridFinder targetAt: 150 @ 80 dragging: #( 2 1 ).
	self assert: target isCellTarget.
	self assert: target isSwap.
	self assert: target swapWithPath equals: #( 2 2 ).
	self deny: target isNoOp

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testOutsideTheGridStaysAnOrdinaryIndexTarget [
	| target |
	target := self gridFinder targetAt: 50 @ 20 dragging: nil.
	self deny: target isCellTarget.
	self assert: target containerPath equals: #(  )

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testPointTargetAllowsDroppingOnTopOfAnExistingChild [
	"Absolute layouts allow overlap on purpose - landing on top of an existing widget is still a
	valid target, never a refusal."
	| target |
	target := self absoluteFinder targetAt: 40 @ 50 dragging: nil.
	self assert: target containerPath equals: #( 1 ).
	self assert: target isPointTarget.
	self deny: target isNoOp

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testPointTargetIndicatorMatchesDraggedWidgetSize [
	"b's own rect in absoluteRects is 80@25 - the indicator must match it exactly, anchored at the
	drop point as its top-left corner (not centred on it)."
	| target |
	target := self absoluteFinder targetAt: 70 @ 90 dragging: #( 1 1 ).
	self assert: target indicator equals: (70 @ 90 corner: 150 @ 115)

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testPointTargetIndicatorUsesADefaultSizeForANewWidget [
	| target expectedCorner |
	target := self absoluteFinder targetAt: 70 @ 90 dragging: nil.
	expectedCorner := 70 @ 90 + DdDropTargetFinder defaultDropIndicatorExtent.
	self assert: target indicator equals: (70 @ 90 corner: expectedCorner)

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testPointTargetTranslatesToLayoutLocalCoordinates [
	| target |
	target := self absoluteFinder targetAt: 70 @ 90 dragging: nil.
	self assert: target containerPath equals: #( 1 ).
	self assert: target isPointTarget.
	self assert: target point equals: 50 @ 60

]

{ #category : 'tests' }
DdDropTargetFinderTest >> testRootWhenBetweenWidgets [
	| target |
	target := self finder targetAt: 100 @ 45 dragging: nil.
	self assert: target containerPath equals: #(  ).
	self assert: target index equals: 2

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testTargetAtDragging [
	"Free cell at the edge is a target."
	| target |
	target := self gridFinder targetAt: 50 @ 145 dragging: nil.
	self assert: target isCellTarget.
	self assert: target cell equals: 1 @ 2.
	self assert: target indicator equals: (0 @ 144 corner: 100 @ 150).
	self deny: target isNoOp

]

{ #category : 'tests - grid' }
DdDropTargetFinderTest >> testWidgetFromOutsideTheGridCanBeDroppedIntoIt [
	| target |
	target := self gridFinder targetAt: 50 @ 145 dragging: #( 1 ).
	self assert: target cell equals: 1 @ 2.
	self deny: target isNoOp

]
