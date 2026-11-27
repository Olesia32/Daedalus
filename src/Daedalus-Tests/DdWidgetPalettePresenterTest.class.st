Class {
	#name : 'DdWidgetPalettePresenterTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdWidgetPalettePresenterTest >> testContainsWorldPoint [
	"A palette that is not shown claims no point."
	self deny: (DdWidgetPalettePresenter new containsWorldPoint: 10 @ 10)

]

{ #category : 'tests' }
DdWidgetPalettePresenterTest >> testSelectedDescriptor [
	"Filter narrows the list."
	| palette list |
	palette := DdWidgetPalettePresenter new.
	list := palette instVarNamed: 'list'.
	self assert: list items size equals: DdWidgetRegistry all size.
	(palette instVarNamed: 'filteredInput') text: 'PICK'.
	self
		assert: (list items collect: [ :each | each label ]) asSet
		equals: #( 'Date picker' 'Time picker' ) asSet.
	self assert: palette selectedDescriptor isNil

]
