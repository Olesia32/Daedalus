"
I know the resize handles of a selected node: their names (#topLeft, #top, ..., #bottomRight), the small squares drawn
for them and the rectangle a node gets when one of them is dragged. All my methods are on the class side.

### Hierarchy
`Object`
`DdResizeHandles` (this is me)

### Public API
- `DdResizeHandles class>>#rectanglesFor:names:` — the squares to draw
- `DdResizeHandles class>>#handleAt:for:names:` — the handle under a point, or nil
- `DdResizeHandles class>>#resized:handle:by:minExtent:` — the rectangle after a drag
"
Class {
	#name : 'DdResizeHandles',
	#superclass : 'Object',
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'constants' }
DdResizeHandles class >> allHandleNames [

	^ #( #topLeft #top #topRight #left #right #bottomLeft #bottom #bottomRight )
]

{ #category : 'geometry' }
DdResizeHandles class >> centerOf: arg1 in: arg2 [

	| tmp1 tmp2 |
	tmp1 := (#( #topLeft #left #bottomLeft ) includes: arg1)
		        ifTrue: [ arg2 left ]
		        ifFalse: [
				        (#( #topRight #right #bottomRight ) includes: arg1)
					        ifTrue: [ arg2 right ]
					        ifFalse: [ arg2 center x ] ].
	tmp2 := (#( #topLeft #top #topRight ) includes: arg1)
		        ifTrue: [ arg2 top ]
		        ifFalse: [
				        (#( #bottomLeft #bottom #bottomRight ) includes: arg1)
					        ifTrue: [ arg2 bottom ]
					        ifFalse: [ arg2 center y ] ].
	(self allHandleNames includes: arg1) ifFalse: [
		^ self error: 'Unknown resize handle: ' , arg1 printString ].
	^ tmp1 @ tmp2
]

{ #category : 'geometry' }
DdResizeHandles class >> handleAt: arg1 for: arg2 names: arg3 [

	(self rectanglesFor: arg2 names: arg3) keysAndValuesDo: [ :arg4 :arg5 |
			((arg5 expandBy: self hitMargin) containsPoint: arg1) ifTrue: [
				^ arg4 ] ].
	^ nil
]

{ #category : 'constants' }
DdResizeHandles class >> handleSize [

	^ 7
]

{ #category : 'constants' }
DdResizeHandles class >> hitMargin [

	^ 2
]

{ #category : 'geometry' }
DdResizeHandles class >> rectanglesFor: arg1 names: arg2 [

	| tmp1 tmp2 |
	tmp1 := self handleSize // 2.
	tmp2 := Dictionary new.
	arg2 do: [ :arg3 |
			| tmp3 |
			tmp3 := self centerOf: arg3 in: arg1.
			tmp2
				at: arg3
				put: (tmp3 - tmp1 corner: tmp3 - tmp1 + self handleSize) ].
	^ tmp2
]

{ #category : 'geometry' }
DdResizeHandles class >> resized: arg1 handle: arg2 by: arg3 minExtent: arg4 [

	| tmp1 tmp2 tmp3 tmp4 |
	tmp1 := arg1 left.
	tmp2 := arg1 top.
	tmp3 := arg1 right.
	tmp4 := arg1 bottom.
	(#( #topLeft #left #bottomLeft ) includes: arg2) ifTrue: [
		tmp1 := arg1 left + arg3 x min: tmp3 - arg4 x ].
	(#( #topRight #right #bottomRight ) includes: arg2) ifTrue: [
		tmp3 := arg1 right + arg3 x max: tmp1 + arg4 x ].
	(#( #topLeft #top #topRight ) includes: arg2) ifTrue: [
		tmp2 := arg1 top + arg3 y min: tmp4 - arg4 y ].
	(#( #bottomLeft #bottom #bottomRight ) includes: arg2) ifTrue: [
		tmp4 := arg1 bottom + arg3 y max: tmp2 + arg4 y ].
	^ tmp1 @ tmp2 corner: tmp3 @ tmp4
]
