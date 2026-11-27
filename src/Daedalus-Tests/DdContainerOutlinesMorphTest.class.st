Class {
	#name : 'DdContainerOutlinesMorphTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdContainerOutlinesMorphTest >> testHidesWhenAnchorIsGone [
	| container outlines |
	container := Morph new.
	container bounds: (0 @ 0 corner: 300 @ 200).
	container openInWorld.
	outlines := DdContainerOutlinesMorph new.
	[ outlines anchorProvider: [ container ]; entriesProvider: [ #(  ) ].
	outlines showIn: container world.
	container delete.
	outlines step.
	self deny: outlines visible ]
		ensure: [ outlines delete ]

]

{ #category : 'tests' }
DdContainerOutlinesMorphTest >> testOutlinesFollowProviders [
	| container child outlines entries |
	container := Morph new.
	container bounds: (0 @ 0 corner: 300 @ 200).
	child := Morph new.
	child bounds: (20 @ 20 corner: 120 @ 80).
	container openInWorld.
	child openInWorld.
	entries := OrderedCollection new.
	outlines := DdContainerOutlinesMorph new.
	[ outlines
		anchorProvider: [ container ];
		entriesProvider: [ entries ].
	outlines showIn: container world.
	self assert: outlines lastEntries equals: entries.
	entries := OrderedCollection new.
	entries add: (child boundsInWorld -> 'Vertical box').
	outlines step.
	self assert: outlines lastEntries equals: entries ]
		ensure: [
			container delete.
			child delete.
			outlines delete ]

]

{ #category : 'tests' }
DdContainerOutlinesMorphTest >> testStep [
	"Step survives failing providers."
	| outlines |
	outlines := DdContainerOutlinesMorph new.
	outlines
		anchorProvider: [ self error: 'boom' ];
		entriesProvider: [ self error: 'boom' ].
	outlines step.
	self deny: outlines visible

]
