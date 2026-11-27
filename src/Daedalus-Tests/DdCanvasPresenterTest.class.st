Class {
	#name : 'DdCanvasPresenterTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdCanvasPresenterTest >> testClippedContentCountsEmptyPanelsDoNot [
	"A fixed-size widget cut off by a clipping panel counts; an empty panel below the bounds does not."
	| outer panel widget empty |
	outer := Morph new
		bounds: (0 @ 0 extent: 100 @ 100);
		yourself.
	panel := Morph new
		bounds: (0 @ 0 extent: 100 @ 100);
		hResizing: #spaceFill;
		vResizing: #spaceFill;
		clipSubmorphs: true;
		yourself.
	empty := Morph new
		bounds: (0 @ 120 extent: 100 @ 0);
		vResizing: #shrinkWrap;
		yourself.
	outer addMorph: panel; addMorph: empty.
	self assert: (DdCanvasPresenter overflowOf: outer) equals: 0 @ 0.
	widget := Morph new
		bounds: (0 @ 80 extent: 50 @ 35);
		yourself.
	panel addMorph: widget.
	self assert: (DdCanvasPresenter overflowOf: outer) equals: 0 @ 15

]

{ #category : 'tests' }
DdCanvasPresenterTest >> testFillingPanelsDoNotCount [
	"A #spaceFill panel a little larger than its owner only follows the owner: counting it would
	grow the form on every step. A fixed-size widget inside it still counts."
	| outer panel widget |
	outer := Morph new
		bounds: (0 @ 0 extent: 100 @ 100);
		yourself.
	panel := Morph new
		bounds: (0 @ 0 extent: 100 @ 120);
		hResizing: #spaceFill;
		vResizing: #spaceFill;
		yourself.
	outer addMorph: panel.
	self assert: (DdCanvasPresenter overflowOf: outer) equals: 0 @ 0.
	widget := Morph new
		bounds: (0 @ 80 extent: 50 @ 35);
		yourself.
	panel addMorph: widget.
	self assert: (DdCanvasPresenter overflowOf: outer) equals: 0 @ 15

]

{ #category : 'tests' }
DdCanvasPresenterTest >> testOverflowOf [
	"Overflow is what sticks out."
	| outer child grandChild |
	outer := Morph new
		bounds: (0 @ 0 extent: 100 @ 100);
		clipSubmorphs: true;
		yourself.
	child := Morph new
		bounds: (10 @ 10 extent: 50 @ 50);
		yourself.
	outer addMorph: child.
	self assert: (DdCanvasPresenter overflowOf: outer) equals: 0 @ 0.
	grandChild := Morph new
		bounds: (20 @ 20 extent: 30 @ 140);
		yourself.
	child addMorph: grandChild.
	self assert: (DdCanvasPresenter overflowOf: outer) equals: 0 @ 60

]

{ #category : 'tests' }
DdCanvasPresenterTest >> testScrolledContentIsNotOverflow [
	| outer scroller content |
	outer := Morph new
		bounds: (0 @ 0 extent: 100 @ 100);
		yourself.
	scroller := TransformMorph new
		bounds: (0 @ 0 extent: 100 @ 50);
		yourself.
	content := Morph new
		bounds: (0 @ 0 extent: 100 @ 900);
		yourself.
	outer addMorph: scroller.
	scroller addMorph: content.
	self assert: (DdCanvasPresenter overflowOf: outer) equals: 0 @ 0

]
