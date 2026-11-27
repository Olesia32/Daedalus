"
I show where a dragged item would be dropped: a line between two children, or a rectangle over a grid cell or a point
in an absolute layout. I am a ghost: I never take part in hit testing, so events reach the widgets under me.

### Hierarchy
`Morph`
`DdDropIndicatorMorph` (this is me)

### Instance Variables
- _indicatorRect_: `Rectangle` — the area shown, or nil when hidden
"
Class {
	#name : 'DdDropIndicatorMorph',
	#superclass : 'Morph',
	#instVars : [
		'indicatorRect'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'geometry testing' }
DdDropIndicatorMorph >> containsPoint: aPoint [
	"A ghost: it never takes part in hit testing, events reach the widgets under it."

	^ false
]

{ #category : 'events - processing' }
DdDropIndicatorMorph >> containsPoint: aPoint event: anEvent [
	^ false
]

{ #category : 'drawing' }
DdDropIndicatorMorph >> drawLine: arg1 on: arg2 [

	| tmp1 tmp2 tmp3 tmp4 |
	tmp1 := DdDesignerTheme selection.
	tmp2 := arg1 center.
	arg1 width >= arg1 height
		ifTrue: [
				tmp3 := arg1 left @ (tmp2 y - 1) corner: arg1 right @ (tmp2 y + 2).
				tmp4 := {
					        (arg1 left @ tmp2 y).
					        (arg1 right @ tmp2 y) } ]
		ifFalse: [
				tmp3 := tmp2 x - 1 @ arg1 top corner: tmp2 x + 2 @ arg1 bottom.
				tmp4 := {
					        (tmp2 x @ arg1 top).
					        (tmp2 x @ arg1 bottom) } ].
	arg2 fillRectangle: tmp3 color: tmp1.
	tmp4 do: [ :arg3 |
		arg2 fillOval: (arg3 - 4 extent: 9 @ 9) color: tmp1 ]
]

{ #category : 'drawing' }
DdDropIndicatorMorph >> drawOn: arg1 [

	indicatorRect ifNil: [ ^ self ] ifNotNil: [ indicatorRect ].
	(self isLine: indicatorRect) ifTrue: [
		^ self drawLine: indicatorRect on: arg1 ].
	nil.
	arg1
		fillRectangle: indicatorRect color: DdDesignerTheme selectionSoft;
		frameRectangle: indicatorRect
		width: 2
		color: DdDesignerTheme selection
]

{ #category : 'actions' }
DdDropIndicatorMorph >> hideIndicator [
	self visible ifTrue: [ self visible: false ]
]

{ #category : 'initialization' }
DdDropIndicatorMorph >> initialize [

	super initialize.
	self
		color: Color transparent;
		visible: false
]

{ #category : 'testing' }
DdDropIndicatorMorph >> isLine: arg1 [

	^ (arg1 width min: arg1 height) <= 4
]

{ #category : 'actions' }
DdDropIndicatorMorph >> showAt: arg1 [

	indicatorRect := arg1.
	self
		bounds: ((self isLine: arg1)
				 ifTrue: [ arg1 expandBy: 5 ]
				 ifFalse: [ arg1 ]);
		changed.
	self visible ifFalse: [ self visible: true ]
]
