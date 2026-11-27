"
I describe where a dragged item would be dropped: the container and either the index among its children, a grid cell,
or a point in an absolute layout. A drop on a taken grid cell swaps the two children. A drop that would leave the item
where it is, is a no-op.

### Hierarchy
`Object`
`DdDropTarget` (this is me)

### Instance Variables
- _containerPath_: `Array` — the path of the container
- _index_: `Integer` — the position among the children of an ordered container
- _cell_: `Point` — the grid cell, for a grid
- _point_: `Point` — the position, for an absolute layout
- _swapWithPath_: `Array` — the path of the child that is swapped, or nil
- _indicator_: `Rectangle` — where the drop indicator is drawn
- _isNoOp_: `Boolean` — true when the drop changes nothing
"
Class {
	#name : 'DdDropTarget',
	#superclass : 'Object',
	#instVars : [
		'containerPath',
		'index',
		'indicator',
		'isNoOp',
		'cell',
		'swapWithPath',
		'point'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'accessing' }
DdDropTarget >> cell [

	^ cell
]

{ #category : 'accessing' }
DdDropTarget >> cell: aPoint [

	cell := aPoint
]

{ #category : 'accessing' }
DdDropTarget >> containerPath [

	^ containerPath
]

{ #category : 'accessing' }
DdDropTarget >> containerPath: arg1 [

	containerPath := arg1
]

{ #category : 'accessing' }
DdDropTarget >> index [

	^ index
]

{ #category : 'accessing' }
DdDropTarget >> index: arg1 [

	index := arg1
]

{ #category : 'accessing' }
DdDropTarget >> indicator [

	^ indicator
]

{ #category : 'accessing' }
DdDropTarget >> indicator: arg1 [

	indicator := arg1
]

{ #category : 'testing' }
DdDropTarget >> isCellTarget [
"A drop into a grid cell (column@row) rather than at an index among siblings."

	^ cell notNil
]

{ #category : 'accessing' }
DdDropTarget >> isNoOp [

	^ isNoOp == true
]

{ #category : 'accessing' }
DdDropTarget >> isNoOp: arg1 [

	isNoOp := arg1
]

{ #category : 'testing' }
DdDropTarget >> isPointTarget [
"A drop at a free pixel position inside an absolute layout, rather than at an index or a grid cell."

	^ point notNil
]

{ #category : 'testing' }
DdDropTarget >> isSwap [
"A drop onto a cell already taken by another widget of the same grid: the two exchange cells
rather than one silently displacing the other."

	^ swapWithPath notNil
]

{ #category : 'accessing' }
DdDropTarget >> point [
	^ point
]

{ #category : 'accessing' }
DdDropTarget >> point: aPoint [
	point := aPoint
]

{ #category : 'printing' }
DdDropTarget >> printOn: aStream [

	aStream
		nextPutAll: 'DropTarget into ';
		print: containerPath.
	self isCellTarget
		ifTrue: [
				aStream
					nextPutAll: ' cell ';
					print: cell ]
		ifFalse: [
				self isPointTarget
					ifTrue: [
							aStream
								nextPutAll: ' point ';
								print: point ]
					ifFalse: [
							aStream
								nextPutAll: ' at ';
								print: index ] ]
]

{ #category : 'accessing' }
DdDropTarget >> swapWithPath [

	^ swapWithPath
]

{ #category : 'accessing' }
DdDropTarget >> swapWithPath: aPathOrNil [

	swapWithPath := aPathOrNil
]
