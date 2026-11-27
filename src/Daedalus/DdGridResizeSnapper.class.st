"
I snap a grid child to cells while it is resized: from the rectangle the user drags I compute the cells it covers, and
the rectangle of those cells that is shown as a preview.

### Hierarchy
`Object`
`DdGridResizeSnapper` (this is me)

### Instance Variables
- _geometry_: `DdGridCellGeometry` — the geometry of the live grid
- _grid_: `DdGridNode` — the grid
- _node_: `DdLayoutNode` — the child being resized

### Public API
- `DdGridResizeSnapper class>>#geometry:node:` — a snapper for a grid child
- `DdGridResizeSnapper>>#cellsFor:handle:` — the position and span for a rectangle
"
Class {
	#name : 'DdGridResizeSnapper',
	#superclass : 'Object',
	#instVars : [
		'geometry',
		'grid',
		'node'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'instance creation' }
DdGridResizeSnapper class >> geometry: aGridCellGeometry node: aGridChildNode [

	^ self new setGeometry: aGridCellGeometry node: aGridChildNode
]

{ #category : 'snapping' }
DdGridResizeSnapper >> cellsFor: aRectangle handle: aName [

	^ geometry
		  cellsFor: aRectangle
		  handle: aName
		  position: node gridPosition
		  span: node gridSpan
]

{ #category : 'snapping' }
DdGridResizeSnapper >> previewFor: aRectangle handle: aName [
"{ the area the widget would take. whether it may take it }."

	| cells |
	cells := self cellsFor: aRectangle handle: aName.
	^ {
		  (geometry rectangleFor: cells first span: cells second).
		  (grid childBlocking: cells first span: cells second ignoring: node)
			  isNil }
]

{ #category : 'initialization' }
DdGridResizeSnapper >> setGeometry: aGridCellGeometry node: aGridChildNode [

	geometry := aGridCellGeometry.
	node := aGridChildNode.
	grid := aGridChildNode parent
]
