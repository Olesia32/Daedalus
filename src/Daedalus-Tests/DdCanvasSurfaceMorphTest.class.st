Class {
	#name : 'DdCanvasSurfaceMorphTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdCanvasSurfaceMorphTest >> testScrollPaneKeepsTheSurfaceAtItsMinimum [
	"In a pane smaller than the form, the surface stays big enough - the pane scrolls."
	| surface pane |
	surface := DdCanvasSurfaceMorph new.
	surface
		extentProvider: [ 900 @ 620 ];
		hResizing: #spaceFill;
		vResizing: #spaceFill.
	pane := GeneralScrollPaneMorph new
		changeScrollerTableLayout;
		scrollTarget: surface;
		yourself.
	pane extent: 300 @ 200.
	pane fullBounds.
	self assert: surface width >= surface minExtent x.
	self assert: surface height >= surface minExtent y.
	self assert: (surface formBounds extent) equals: 900 @ 620

]

{ #category : 'tests' }
DdCanvasSurfaceMorphTest >> testSurfaceIsNeverSmallerThanTheForm [
	| surface |
	surface := DdCanvasSurfaceMorph new.
	surface extentProvider: [ 900 @ 620 ].
	self assert: surface minExtent equals: 900 @ 620 + (2 * surface margin) + (4 @ 5)

]
