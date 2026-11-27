Class {
	#name : 'DdDropIndicatorMorphTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdDropIndicatorMorphTest >> testIsAGhost [
	| indicator |
	indicator := DdDropIndicatorMorph new.
	self deny: indicator visible.
	self deny: (indicator containsPoint: 5 @ 5).
	indicator showAt: (0 @ 0 corner: 10 @ 2).
	self assert: indicator visible.
	indicator hideIndicator.
	self deny: indicator visible

]

{ #category : 'tests' }
DdDropIndicatorMorphTest >> testShowAt [
	"A line gets room for its caps an area does not."
	| indicator |
	indicator := DdDropIndicatorMorph new.
	indicator showAt: (10 @ 10 corner: 110 @ 12).
	self assert: indicator bounds equals: (5 @ 5 corner: 115 @ 17).
	indicator showAt: (10 @ 10 corner: 110 @ 60).
	self assert: indicator bounds equals: (10 @ 10 corner: 110 @ 60)

]
