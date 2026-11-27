Class {
	#name : 'DdAbsoluteLayoutTest',
	#superclass : 'TestCase',
	#instVars : [
		'layout'
	],
	#category : 'Daedalus-AbsoluteLayout-Tests',
	#package : 'Daedalus-AbsoluteLayout-Tests'
}

{ #category : 'running' }
DdAbsoluteLayoutTest >> setUp [
	super setUp.
	layout := DdAbsoluteLayout new

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testAdapterName [
	self assert: layout adapterName equals: #AbsoluteAdapter

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testAdd [
	"Elements are added in order."
	| first second |
	layout add: (first := SpButtonPresenter new).
	layout add: (second := SpButtonPresenter new).
	self assert: layout children equals: {
			first.
			second }

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testAddAtPoint [
	"Add at point keeps natural extent."
	| button |
	layout add: (button := SpButtonPresenter new) atPoint: 10 @ 20.
	self assert: (layout positionOf: button) equals: 10 @ 20.
	self assert: (layout extentOf: button) isNil

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testAddAtPointExtent [
	| button |
	layout
		add: (button := SpButtonPresenter new)
		atPoint: 10 @ 20
		extent: 100 @ 30.
	self assert: (layout positionOf: button) equals: 10 @ 20.
	self assert: (layout extentOf: button) equals: 100 @ 30.
	self
		assert: (layout boundsOf: button)
		equals: (10 @ 20 extent: 100 @ 30)

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testAddBounds [
	| button |
	layout
		add: (button := SpButtonPresenter new)
		bounds: (10 @ 20 corner: 110 @ 50).
	self assert: (layout positionOf: button) equals: 10 @ 20.
	self assert: (layout extentOf: button) equals: 100 @ 30

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testAddWithConstraints [
	| button |
	layout
		add: (button := SpButtonPresenter new)
		withConstraints: [ :constraints |
				constraints
					position: 1 @ 2;
					extent: 3 @ 4 ].
	self
		assert: (layout constraintsFor: button) class
		equals: DdAbsoluteConstraints.
	self assert: (layout boundsOf: button) equals: (1 @ 2 extent: 3 @ 4)

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testAddingTheSameChildTwiceRaisesError [
	| button |
	layout add: (button := SpButtonPresenter new) atPoint: 10 @ 20.
	self should: [ layout add: button atPoint: 30 @ 40 ] raise: Error.
	self assert: (layout positionOf: button) equals: 10 @ 20.
	self assert: layout children size equals: 1

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testChildCanBeASymbol [
	layout add: #button atPoint: 10 @ 20 extent: 100 @ 30.
	self assert: layout children equals: { #button }.
	self assert: (layout positionOf: #button) equals: 10 @ 20

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testConstraintsClass [
	self assert: layout constraintsClass equals: DdAbsoluteConstraints

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testInitialLayoutIsEmpty [
	self assert: layout isEmpty

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testLayoutWithOneElementIsNotEmpty [
	layout add: SpButtonPresenter new.
	self deny: layout isEmpty

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testMoveToPoint [
	| button |
	layout
		add: (button := SpButtonPresenter new)
		atPoint: 10 @ 20
		extent: 100 @ 30.
	layout move: button toPoint: 50 @ 60.
	self assert: (layout positionOf: button) equals: 50 @ 60.
	self assert: (layout extentOf: button) equals: 100 @ 30

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testNestedInAnotherAbsoluteLayout [
	| inner button |
	inner := DdAbsoluteLayout new.
	inner
		add: (button := SpButtonPresenter new)
		atPoint: 5 @ 5
		extent: 20 @ 20.
	layout add: inner atPoint: 100 @ 100 extent: 200 @ 200.
	self assert: layout children equals: { inner }.
	self assert: (layout parentLayoutOf: button) equals: inner

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testPlaceBounds [
	| button |
	layout add: (button := SpButtonPresenter new).
	layout place: button bounds: (5 @ 6 extent: 7 @ 8).
	self assert: (layout boundsOf: button) equals: (5 @ 6 extent: 7 @ 8)

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testPositionOf [
	"Add without position places child at origin."
	| button |
	layout add: (button := SpButtonPresenter new).
	self assert: (layout positionOf: button) equals: 0 @ 0.
	self assert: (layout extentOf: button) isNil

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testRemoveAll [
	layout add: SpButtonPresenter new.
	layout add: SpLabelPresenter new.
	layout removeAll.
	self assert: layout isEmpty

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testRemoveAllWithNonPresenterChildren [
	layout add: 'a text' atPoint: 1 @ 1.
	layout add: #aSymbol atPoint: 2 @ 2.
	layout removeAll.
	self assert: layout isEmpty

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testRemoveElementFromLayoutTakesItOut [
	| button |
	layout add: (button := SpButtonPresenter new).
	layout remove: button.
	self assert: layout isEmpty

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testReplaceAtIndexWith [
	| p1 toReplace p3 replacement |
	layout add: (p1 := SpLabelPresenter new).
	layout add: (toReplace := SpLabelPresenter new).
	layout add: (p3 := SpLabelPresenter new).

	replacement := SpButtonPresenter new.
	layout replaceAtIndex: 2 with: replacement.

	self assert: layout children equals: {
			p1.
			replacement.
			p3 }

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testReplaceWith [
	"Replace with keeps place and constraints."
	| p1 toReplace p3 replacement |
	layout add: (p1 := SpLabelPresenter new) atPoint: 1 @ 1.
	layout
		add: (toReplace := SpLabelPresenter new)
		atPoint: 10 @ 20
		extent: 100 @ 30.
	layout add: (p3 := SpLabelPresenter new) atPoint: 3 @ 3.

	replacement := SpButtonPresenter new.
	layout replace: toReplace with: replacement.

	self assert: layout children equals: {
			p1.
			replacement.
			p3 }.
	self
		assert: (layout boundsOf: replacement)
		equals: (10 @ 20 extent: 100 @ 30)

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testReplaceWithWithConstraints [
	"Replace with new constraints."
	| old new |
	layout add: (old := SpLabelPresenter new) atPoint: 1 @ 1.
	new := SpButtonPresenter new.
	layout
		replace: old
		with: new
		withConstraints:
		(DdAbsoluteConstraints atPoint: 50 @ 60 extent: 70 @ 80).
	self assert: layout children equals: { new }.
	self assert: (layout boundsOf: new) equals: (50 @ 60 extent: 70 @ 80)

]

{ #category : 'tests' }
DdAbsoluteLayoutTest >> testResizeToExtent [
	| button |
	layout
		add: (button := SpButtonPresenter new)
		atPoint: 10 @ 20
		extent: 100 @ 30.
	layout resize: button toExtent: 200 @ 40.
	self assert: (layout positionOf: button) equals: 10 @ 20.
	self assert: (layout extentOf: button) equals: 200 @ 40

]
