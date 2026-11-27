Class {
	#name : 'DdSelectionGlassMorphTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdSelectionGlassMorphTest >> testFrameFollowsProvider [
	| first second current glass |
	first := Morph new.
	first bounds: (20 @ 30 corner: 120 @ 80).
	second := Morph new.
	second bounds: (200 @ 50 corner: 260 @ 90).
	first openInWorld.
	second openInWorld.
	current := first.
	glass := DdSelectionGlassMorph new.
	[
		glass targetProvider: [ current ].
		glass showIn: first world.
		self assert: glass frameRectangle equals: first boundsInWorld.
		current := second.
		glass step.
		self assert: glass frameRectangle equals: second boundsInWorld ]
		ensure: [
				first delete.
				second delete.
				glass delete ]

]

{ #category : 'tests' }
DdSelectionGlassMorphTest >> testFrameRectangle [
	"Frame follows live target."
	| target glass |
	target := Morph new.
	target bounds: (20 @ 30 corner: 120 @ 80).
	glass := DdSelectionGlassMorph new.
	self assert: glass frameRectangle isNil.
	target openInWorld.
	[
		glass targetMorph: target.
		self assert: glass frameRectangle equals: target boundsInWorld ]
		ensure: [ target delete ].
	self assert: glass frameRectangle isNil

]

{ #category : 'tests' }
DdSelectionGlassMorphTest >> testHidesWhenTargetIsGone [
	| target glass |
	target := Morph new.
	target bounds: (20 @ 30 corner: 120 @ 80).
	target openInWorld.
	glass := DdSelectionGlassMorph new.
	[
		glass targetMorph: target.
		glass showIn: target world.
		target delete.
		glass step.
		self assert: glass frameRectangle isNil.
		self deny: glass visible ] ensure: [ glass delete ]

]

{ #category : 'tests' }
DdSelectionGlassMorphTest >> testIgnoresMouse [
	self deny: (DdSelectionGlassMorph new handlesMouseDown: nil)

]

{ #category : 'tests' }
DdSelectionGlassMorphTest >> testIsTransparentToHitTesting [
	| glass |
	glass := DdSelectionGlassMorph new.
	glass bounds: (0 @ 0 corner: 100 @ 100).
	self deny: (glass containsPoint: 50 @ 50).
	self deny: (glass containsPoint: 50 @ 50 event: nil)

]

{ #category : 'tests' }
DdSelectionGlassMorphTest >> testStep [
	"Step survives failing provider."
	| glass |
	glass := DdSelectionGlassMorph new.
	glass targetProvider: [ self error: 'boom' ].
	glass step.
	self assert: glass frameRectangle isNil

]
