Class {
	#name : 'DdMorphicAbsoluteAdapterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'layout',
		'window'
	],
	#category : 'Daedalus-AbsoluteLayout-Tests',
	#package : 'Daedalus-AbsoluteLayout-Tests'
}

{ #category : 'helpers' }
DdMorphicAbsoluteAdapterTest >> buildPanel [
"Build the widget without opening a window"

	presenter layout: layout.
	^ presenter buildWithLayout: layout

]

{ #category : 'helpers' }
DdMorphicAbsoluteAdapterTest >> offsetOf: aPresenter [
"Position of the widget of aPresenter, relative to the panel of the layout"

	^ (self widgetOf: aPresenter) position - self panel position

]

{ #category : 'helpers' }
DdMorphicAbsoluteAdapterTest >> openPresenter [
	presenter layout: layout.
	window := presenter open.
	self currentWorld doOneCycle

]

{ #category : 'helpers' }
DdMorphicAbsoluteAdapterTest >> panel [
	^ presenter adapter widget

]

{ #category : 'running' }
DdMorphicAbsoluteAdapterTest >> setUp [
	super setUp.
	presenter := SpPresenter new.
	layout := DdAbsoluteLayout new

]

{ #category : 'running' }
DdMorphicAbsoluteAdapterTest >> tearDown [
	window ifNotNil: [ window close ].
	super tearDown

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testAdapterIsRegisteredInMorphicBindings [
"If this fails, the adapter was not found by name: check DdMorphicAbsoluteAdapter class>>#adaptingName
against the way SpAdapterBindings collects the adapters."

	self
		assert:
		(SpMorphicAdapterBindings new adapterClass: #AbsoluteAdapter)
		equals: DdMorphicAbsoluteAdapter

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testChildAddedWhileOpenIsPlaced [
	| first late |
	layout
		add: (first := presenter newButton label: 'First')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	self openPresenter.
	layout
		add: (late := presenter newButton label: 'Late')
		atPoint: 30 @ 80
		extent: 120 @ 40.
	self currentWorld doOneCycle.
	self assert: (self offsetOf: late) equals: 30 @ 80.
	self assert: (self offsetOf: first) equals: 10 @ 20

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testChildFrameIsAbsolute [
	| button frame |
	layout
		add: (button := presenter newButton label: 'Ok')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	self buildPanel.
	frame := (self widgetOf: button) layoutFrame.
	self assert: frame leftFraction equals: 0.
	self assert: frame topFraction equals: 0.
	self assert: frame rightFraction equals: 0.
	self assert: frame bottomFraction equals: 0.
	self assert: frame leftOffset equals: 10.
	self assert: frame topOffset equals: 20.
	self assert: frame rightOffset equals: 130.
	self assert: frame bottomOffset equals: 60

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testChildIsPlacedAtAbsolutePositionInAWindow [
	| button |
	layout
		add: (button := presenter newButton label: 'Ok')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	self openPresenter.
	self assert: (self offsetOf: button) equals: 10 @ 20.
	self assert: (self widgetOf: button) extent equals: 120 @ 40

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testChildKeepsPositionWhenWindowIsResized [
	| button |
	layout
		add: (button := presenter newButton label: 'Ok')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	self openPresenter.
	self panel extent: self panel extent + (100 @ 100).
	self currentWorld doOneCycle.
	self assert: (self offsetOf: button) equals: 10 @ 20.
	self assert: (self widgetOf: button) extent equals: 120 @ 40

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testChildWithoutExtentKeepsItsNaturalExtent [
	| button frame widget |
	layout
		add: (button := presenter newButton label: 'Ok')
		atPoint: 10 @ 20.
	self buildPanel.
	widget := self widgetOf: button.
	frame := widget layoutFrame.
	self
		assert: frame rightOffset - frame leftOffset
			@ (frame bottomOffset - frame topOffset)
		equals: widget extent

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testLastAddedChildIsOnTop [
	| below onTop panel |
	layout
		add: (below := presenter newButton label: 'Below')
		atPoint: 10 @ 10
		extent: 120 @ 40.
	layout
		add: (onTop := presenter newButton label: 'On top')
		atPoint: 20 @ 20
		extent: 120 @ 40.
	panel := self buildPanel.
	self
		assert: panel submorphs first
		identicalTo: (self widgetOf: onTop).
	self assert: panel submorphs last identicalTo: (self widgetOf: below).
	self
		assert: layout adapter children first
		identicalTo: (self widgetOf: below)

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testLayout [
	"Built widget uses proportional layout policy."
	| panel |
	layout
		add: (presenter newButton label: 'Ok')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	panel := self buildPanel.
	self assert: panel layoutPolicy class equals: ProportionalLayout

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testMoveToPointRelocatesAnOpenedChild [
	| button |
	layout
		add: (button := presenter newButton label: 'Ok')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	self openPresenter.
	layout move: button toPoint: 50 @ 60.
	self currentWorld doOneCycle.
	self assert: (self offsetOf: button) equals: 50 @ 60.
	self assert: (self widgetOf: button) extent equals: 120 @ 40

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testPanelGrowsToFitChildren [
	| panel |
	layout
		add: (presenter newButton label: 'Ok')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	panel := self buildPanel.
	self assert: panel extent >= (130 @ 60)

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testRemove [
	"Child removed while open leaves the widget tree."
	| first second |
	layout
		add: (first := presenter newButton label: 'First')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	layout
		add: (second := presenter newButton label: 'Second')
		atPoint: 10 @ 80
		extent: 120 @ 40.
	self openPresenter.
	layout remove: first.
	self currentWorld doOneCycle.
	self assert: layout adapter children size equals: 1.
	self
		assert: layout adapter children first
		identicalTo: (self widgetOf: second)

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testRemoveAll [
	"Remove all empties the panel."
	layout
		add: (presenter newButton label: 'First')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	layout
		add: (presenter newButton label: 'Second')
		atPoint: 10 @ 80
		extent: 120 @ 40.
	self openPresenter.
	layout removeAll.
	self assert: layout adapter children isEmpty

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testReplaceWith [
	"Replaced child keeps placement."
	| old new |
	layout
		add: (old := presenter newButton label: 'Old')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	self openPresenter.
	layout replace: old with: (new := presenter newButton label: 'New').
	self currentWorld doOneCycle.
	self assert: layout adapter children size equals: 1.
	self assert: (self offsetOf: new) equals: 10 @ 20.
	self assert: (self widgetOf: new) extent equals: 120 @ 40

]

{ #category : 'tests' }
DdMorphicAbsoluteAdapterTest >> testResizeToExtentResizesAnOpenedChild [
	| button |
	layout
		add: (button := presenter newButton label: 'Ok')
		atPoint: 10 @ 20
		extent: 120 @ 40.
	self openPresenter.
	layout resize: button toExtent: 200 @ 50.
	self currentWorld doOneCycle.
	self assert: (self offsetOf: button) equals: 10 @ 20.
	self assert: (self widgetOf: button) extent equals: 200 @ 50

]

{ #category : 'helpers' }
DdMorphicAbsoluteAdapterTest >> widgetOf: aPresenter [
	^ aPresenter adapter widget

]
