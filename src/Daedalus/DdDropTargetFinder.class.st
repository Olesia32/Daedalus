"
I find the drop target under a point. I walk the layout model from the root, take the deepest container that contains the
point and can accept the dragged item (not the item itself or one of its descendants), and ask the geometry of that
container's kind for the index, cell or point.

### Hierarchy
`Object`
`DdDropTargetFinder` (this is me)

### Instance Variables
- _root_: `DdLayoutNode` — the root of the model
- _rectangleAt_: `BlockClosure` — node path -> its world bounds
- _gridGeometryAt_: `BlockClosure` — node path -> the `DdGridCellGeometry` of a grid, or nil

### Public API
- `DdDropTargetFinder class>>#root:rectangles:` — a finder over a model
- `DdDropTargetFinder>>#targetAt:dragging:` — the `DdDropTarget` under a point, or nil
"
Class {
	#name : 'DdDropTargetFinder',
	#superclass : 'Object',
	#instVars : [
		'root',
		'rectangleAt',
		'gridGeometryAt'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'constants' }
DdDropTargetFinder class >> defaultDropIndicatorExtent [
"A reasonable guess for a new widget's size before it has a morph of its own to measure -
only used to draw the drop indicator, never the widget's actual (natural) extent."

	^ 80 @ 25
]

{ #category : 'instance creation' }
DdDropTargetFinder class >> root: arg1 rectangles: arg2 [

	^ self new setRoot: arg1 rectangles: arg2
]

{ #category : 'finding' }
DdDropTargetFinder >> canDropInto: aNode dragging: aDraggedNode point: aPoint [

	| rectangle |
	aNode isContainerNode ifFalse: [ ^ false ].
	rectangle := rectangleAt value: aNode path.
	(rectangle notNil and: [ rectangle containsPoint: aPoint ]) ifFalse: [
		^ false ].
	(aDraggedNode notNil and: [
		 aNode == aDraggedNode or: [ aNode isDescendantOf: aDraggedNode ] ])
		ifTrue: [ ^ false ].
	(aNode acceptsCellDrops or: [ aNode acceptsPointDrops ]) ifTrue: [
		^ true ].
	aDraggedNode ifNil: [ ^ aNode canAcceptChild ].
	^ aNode canAcceptChild or: [ aDraggedNode parent == aNode ]
]

{ #category : 'finding' }
DdDropTargetFinder >> cellTargetIn: aGrid at: aPoint dragging: aDragged [
"The cell is taken from the grid's real cells when the canvas can measure them; the old
estimate from the widgets (DdGridGeometry) is only the fallback."

	| entries found cell occupantEntry occupant swapPath isNoOp geometry gridRectangle |
	entries := OrderedCollection new.
	aGrid children do: [ :child |
			| position rectangle |
			position := child gridPosition.
			rectangle := rectangleAt value: child path.
			(position notNil and: [ rectangle notNil ]) ifTrue: [
					entries add: {
							position.
							child gridSpan.
							rectangle.
							child } ] ].
	gridRectangle := rectangleAt value: aGrid path.
	geometry := gridGeometryAt ifNotNil: [ :block |
		            block value: aGrid path ].
	found := geometry
		         ifNotNil: [ geometry cellAt: aPoint in: gridRectangle ]
		         ifNil: [
		         DdGridGeometry
			         cellAt: aPoint
			         entries: entries
			         in: gridRectangle ].
	cell := found first.
	occupantEntry := DdGridGeometry
		                 entryCovering: cell
		                 in:
		                 (entries reject: [ :each | each fourth == aDragged ]).
	occupant := occupantEntry ifNotNil: [ occupantEntry fourth ].
	swapPath := nil.
	occupant
		ifNil: [
				isNoOp := aDragged notNil and: [
					          aDragged parent == aGrid and: [
						          aDragged gridPosition = cell ] ] ]
		ifNotNil: [
				(aDragged notNil and: [ aDragged parent == aGrid ])
					ifTrue: [
							swapPath := occupant path.
							isNoOp := false ]
					ifFalse: [ isNoOp := true ] ].
	^ DdDropTarget new
		  containerPath: aGrid path;
		  cell: cell;
		  swapWithPath: swapPath;
		  indicator: found second;
		  isNoOp: isNoOp;
		  yourself
]

{ #category : 'initialization' }
DdDropTargetFinder >> gridGeometryAt: aOneArgBlock [
"aOneArgBlock answers the DdGridCellGeometry of the grid at a given path, or nil."

	gridGeometryAt := aOneArgBlock
]

{ #category : 'finding' }
DdDropTargetFinder >> pointTargetIn: aLayout at: aPoint dragging: aDragged [

	| rectangle localPoint size |
	rectangle := rectangleAt value: aLayout path.
	localPoint := aPoint - rectangle origin.
	size := (aDragged ifNotNil: [ rectangleAt value: aDragged path ])
		        ifNotNil: [ :draggedRectangle | draggedRectangle extent ]
		        ifNil: [ self class defaultDropIndicatorExtent ].
	^ DdDropTarget new
		  containerPath: aLayout path;
		  point: localPoint;
		  indicator: (aPoint corner: aPoint + size);
		  isNoOp: false;
		  yourself
]

{ #category : 'initialization' }
DdDropTargetFinder >> setRoot: arg1 rectangles: arg2 [

	root := arg1.
	rectangleAt := arg2
]

{ #category : 'finding' }
DdDropTargetFinder >> targetAt: aPoint dragging: aDraggedPathOrNil [

	| dragged best rectangles horizontal index |
	root ifNil: [ ^ nil ].
	dragged := aDraggedPathOrNil ifNotNil: [ :path |
		           root nodeAtPath: path ].
	best := nil.
	root allNodesDo: [ :node |
			(self canDropInto: node dragging: dragged point: aPoint) ifTrue: [
					(best isNil or: [ node path size > best path size ]) ifTrue: [
						best := node ] ] ].
	best ifNil: [ ^ nil ].
	best acceptsCellDrops ifTrue: [
		^ self cellTargetIn: best at: aPoint dragging: dragged ].
	best acceptsPointDrops ifTrue: [
		^ self pointTargetIn: best at: aPoint dragging: dragged ].
	rectangles := ((best children reject: [ :child | child == dragged ])
		               collect: [ :child | rectangleAt value: child path ])
		              select: [ :each | each notNil ].
	horizontal := best isHorizontal.
	index := DdDropGeometry
		         indexAt: aPoint
		         among: rectangles
		         horizontal: horizontal.
	^ DdDropTarget new
		  containerPath: best path;
		  index: index;
		  indicator: (DdDropGeometry
				   indicatorAt: index
				   among: rectangles
				   in: (rectangleAt value: best path)
				   horizontal: horizontal);
		  isNoOp: (dragged notNil and: [
						   dragged parent == best and: [
								   (best children identityIndexOf: dragged) = index ] ]);
		  yourself
]
