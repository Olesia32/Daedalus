"
I am the drawing surface of the canvas. I draw the background with a grid of minor and major lines and a sheet with a
shadow under the form, and keep the preview of the edited presenter centered on me at its own size.

### Hierarchy
`Morph`
`DdCanvasSurfaceMorph` (this is me)

### Instance Variables
- _previewProvider_: `BlockClosure` — answers the current preview morph
- _extentProvider_: `BlockClosure` — answers the size the form should have
"
Class {
	#name : 'DdCanvasSurfaceMorph',
	#superclass : 'Morph',
	#instVars : [
		'previewProvider',
		'extentProvider'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'colors' }
DdCanvasSurfaceMorph >> backgroundColor [

	^ Color r: 0.6 g: 0.66 b: 0.74
]

{ #category : 'private' }
DdCanvasSurfaceMorph >> currentPreview [

	^ [
		  | tmp1 tmp3 |
		  tmp3 := tmp1 := previewProvider.
		  tmp3 ifNotNil: [ tmp1 value ] ]
		  on: Error
		  do: [ ]
]

{ #category : 'drawing' }
DdCanvasSurfaceMorph >> drawGridOn: arg1 anchoredAt: arg2 [

	| tmp1 tmp2 tmp3 tmp4 |
	tmp1 := self bounds.
	tmp2 := self minorStep.
	tmp3 := arg2 x - (arg2 x - tmp1 left // tmp2 * tmp2).
	[ tmp3 <= tmp1 right ] whileTrue: [
			arg1
				fillRectangle: (tmp3 @ tmp1 top extent: 1 @ tmp1 height)
				color: (self isMajorOffset: tmp3 - arg2 x).
			tmp3 := tmp3 + tmp2 ].
	tmp4 := arg2 y - (arg2 y - tmp1 top // tmp2 * tmp2).
	[ tmp4 <= tmp1 bottom ] whileTrue: [
			arg1
				fillRectangle: (tmp1 left @ tmp4 extent: tmp1 width @ 1)
				color: (self isMajorOffset: tmp4 - arg2 y).
			tmp4 := tmp4 + tmp2 ]
]

{ #category : 'drawing' }
DdCanvasSurfaceMorph >> drawOn: arg1 [

	| tmp1 |
	arg1 fillRectangle: self bounds color: self backgroundColor.
	tmp1 := self formBounds.
	self drawGridOn: arg1 anchoredAt: self previewBounds origin.
	arg1
		fillRectangle: (tmp1 translateBy: 3 @ 4)
		color: (Color black alpha: 0.18);
		fillRectangle: (tmp1 expandBy: 1) color: (Color black alpha: 0.4);
		fillRectangle: tmp1 color: self sheetColor
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> extent: arg1 [

	super extent: arg1.
	[ self syncPreview ]
		on: Error
		do: [ :arg2 |  ]
]

{ #category : 'accessing' }
DdCanvasSurfaceMorph >> extentProvider: arg1 [

	extentProvider := arg1
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> formBounds [
	"The form keeps its own size and lies centered on the surface; it only shrinks when the surface
is too small to hold it with the margin around."

	| available extent |
	available := self bounds insetBy: self margin.
	extent := self formExtent max: 50 @ 50.
	^ Rectangle center: available center extent: extent
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> formExtent [

	| tmp5 |
	tmp5 := [
		        | tmp1 tmp3 |
		        tmp3 := tmp1 := extentProvider.
		        tmp3 ifNotNil: [ tmp1 value ] ]
		        on: Error
		        do: [ ].
	^ tmp5 ifNil: [ 480 @ 360 ] ifNotNil: [ tmp5 ]
]

{ #category : 'initialization' }
DdCanvasSurfaceMorph >> initialize [

	super initialize.
	self
		color: self backgroundColor;
		borderWidth: 0;
		clipSubmorphs: true
]

{ #category : 'drawing' }
DdCanvasSurfaceMorph >> isMajorOffset: arg1 [

	^ arg1 // self minorStep \\ self majorEvery = 0
		  ifTrue: [ self majorLineColor ]
		  ifFalse: [ self minorLineColor ]
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> majorEvery [

	^ 5
]

{ #category : 'colors' }
DdCanvasSurfaceMorph >> majorLineColor [

	^ Color r: 0.72 g: 0.78 b: 0.86
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> margin [

	^ 24
]

{ #category : 'layout' }
DdCanvasSurfaceMorph >> minExtent [
	"Never smaller than the form with its margin and shadow: the scroll pane around the surface
	then scrolls instead of squeezing the form."
	^ (self formExtent max: 50 @ 50) + (2 * self margin) + (4 @ 5)
]

{ #category : 'colors' }
DdCanvasSurfaceMorph >> minorLineColor [

	^ Color r: 0.65 g: 0.71 b: 0.79
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> minorStep [

	^ 10
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> previewBounds [

	^ self formBounds insetBy: self sheetPadding
]

{ #category : 'accessing' }
DdCanvasSurfaceMorph >> previewProvider: arg1 [

	previewProvider := arg1
]

{ #category : 'colors' }
DdCanvasSurfaceMorph >> sheetColor [

	| tmp1 tmp2 |
	tmp1 := self currentPreview.
	(tmp1 notNil and: [ tmp1 color isTransparent not ]) ifTrue: [
		^ tmp1 color ].
	nil.
	tmp2 := owner.
	[ tmp2 notNil ] whileTrue: [
			(tmp2 color isColor and: [ tmp2 color isTransparent not ]) ifTrue: [
				^ tmp2 color ].
			nil.
			tmp2 := tmp2 owner ].
	^ Smalltalk ui theme backgroundColor
]

{ #category : 'geometry' }
DdCanvasSurfaceMorph >> sheetPadding [

	^ 8
]

{ #category : 'stepping and presenter' }
DdCanvasSurfaceMorph >> step [

	[ self syncPreview ]
		on: Error
		do: [ :arg1 |  ]
]

{ #category : 'stepping and presenter' }
DdCanvasSurfaceMorph >> stepTime [

	^ 100
]

{ #category : 'layout' }
DdCanvasSurfaceMorph >> syncPreview [

	| tmp1 tmp2 |
	tmp1 := self currentPreview.
	self submorphs copy do: [ :arg1 |
		arg1 == tmp1 ifFalse: [ arg1 delete ] ].
	tmp1 ifNil: [ ^ self ] ifNotNil: [ tmp1 ].
	tmp1 owner == self ifFalse: [ self addMorph: tmp1 ].
	tmp2 := self previewBounds.
	tmp1 bounds = tmp2 ifTrue: [ ^ self ].
	nil.
	tmp1 bounds: tmp2.
	self changed
]

{ #category : 'stepping and presenter' }
DdCanvasSurfaceMorph >> wantsSteps [

	^ true
]
