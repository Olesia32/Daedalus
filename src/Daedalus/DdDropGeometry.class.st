"
I compute where an item dropped into an ordered container goes. From the rectangles of the children I find the index the
dragged item takes and the line where the drop indicator is drawn. All my methods are on the class side.

### Hierarchy
`Object`
`DdDropGeometry` (this is me)

### Public API
- `DdDropGeometry class>>#indexAt:among:horizontal:` — the 1-based position for a point
- `DdDropGeometry class>>#indicatorAt:among:in:horizontal:` — the rectangle of the indicator line
"
Class {
	#name : 'DdDropGeometry',
	#superclass : 'Object',
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'geometry' }
DdDropGeometry class >> boundaryBefore: arg1 among: arg2 horizontal: arg3 [

	| tmp1 tmp2 |
	arg1 <= 1 ifTrue: [
		^ self leadingEdgeOf: arg2 first horizontal: arg3 ].
	nil.
	arg1 > arg2 size ifTrue: [
		^ self trailingEdgeOf: arg2 last horizontal: arg3 ].
	nil.
	tmp1 := self trailingEdgeOf: (arg2 at: arg1 - 1) horizontal: arg3.
	tmp2 := self leadingEdgeOf: (arg2 at: arg1) horizontal: arg3.
	^ tmp1 + tmp2 // 2
]

{ #category : 'geometry' }
DdDropGeometry class >> indexAt: arg1 among: arg2 horizontal: arg3 [

	| tmp1 |
	tmp1 := arg3
		        ifTrue: [ arg1 x ]
		        ifFalse: [ arg1 y ].
	^ 1 + (arg2 count: [ :arg4 |
			   (arg3
				    ifTrue: [ arg4 center x ]
				    ifFalse: [ arg4 center y ]) < tmp1 ])
]

{ #category : 'geometry' }
DdDropGeometry class >> indicatorAt: arg1 among: arg2 in: arg3 horizontal: arg4 [

	| tmp1 tmp2 |
	arg2 isEmpty ifTrue: [ ^ arg3 insetBy: 3 ].
	nil.
	tmp1 := self boundaryBefore: arg1 among: arg2 horizontal: arg4.
	tmp2 := arg4
		        ifTrue: [
		        tmp1 - 1 @ arg3 top corner: tmp1 + 1 @ arg3 bottom ]
		        ifFalse: [
		        arg3 left @ (tmp1 - 1) corner: arg3 right @ (tmp1 + 1) ].
	^ tmp2 intersect: arg3
]

{ #category : 'geometry' }
DdDropGeometry class >> leadingEdgeOf: arg1 horizontal: arg2 [

	^ arg2
		  ifTrue: [ arg1 left ]
		  ifFalse: [ arg1 top ]
]

{ #category : 'geometry' }
DdDropGeometry class >> trailingEdgeOf: arg1 horizontal: arg2 [

	^ arg2
		  ifTrue: [ arg1 right ]
		  ifFalse: [ arg1 bottom ]
]
