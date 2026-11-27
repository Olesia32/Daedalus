Class {
	#name : 'DdInputShieldMorphTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdInputShieldMorphTest >> testCoversAndFollowsItsContainerInWorldCoordinates [
	"A tiny stub standing in for the canvas, so this exercises the shield's own geometry logic
	without needing a full Spec presenter tree. The container sits inside its own owner (standing
	in for the preview's panel) so this also proves the shield never becomes a sibling there - it
	must end up owned by the World, not by that owner."
	| innerOwner container stub shield |
	innerOwner := Morph new.
	innerOwner openInWorld.
	innerOwner position: 50 @ 50.
	container := Morph new.
	container bounds: (10 @ 10 corner: 210 @ 110).
	innerOwner addMorph: container.
	stub := DdPreviewContainerStub new container: container.
	shield := DdInputShieldMorph new canvas: stub; yourself.
	[ shield step.
	self assert: shield visible.
	self deny: shield owner == innerOwner.
	self assert: shield owner == container world.
	self assert: shield bounds equals: container boundsInWorld.
	innerOwner position: 90 @ 90.
	shield step.
	self assert: shield bounds equals: container boundsInWorld ]
		ensure: [ shield delete. innerOwner delete ]

]

{ #category : 'tests' }
DdInputShieldMorphTest >> testHandlesMouseDown [
	"Claims mouse down."
	self assert: (DdInputShieldMorph new handlesMouseDown: nil)

]

{ #category : 'tests' }
DdInputShieldMorphTest >> testHidesWhenContainerLeavesTheWorld [
	| innerOwner container stub shield |
	innerOwner := Morph new.
	innerOwner openInWorld.
	container := Morph new.
	container bounds: (10 @ 10 corner: 210 @ 110).
	innerOwner addMorph: container.
	stub := DdPreviewContainerStub new container: container.
	shield := DdInputShieldMorph new canvas: stub; yourself.
	[ shield step.
	self assert: shield visible.
	innerOwner delete.
	shield step.
	self deny: shield visible ]
		ensure: [ shield delete. innerOwner delete ]

]

{ #category : 'tests' }
DdInputShieldMorphTest >> testHidesWhenThereIsNoPreview [
	| shield |
	shield := DdInputShieldMorph new canvas: (DdPreviewContainerStub new container: nil); yourself.
	shield openInWorld.
	[ shield step.
	self deny: shield visible ]
		ensure: [ shield delete ]

]

{ #category : 'tests' }
DdInputShieldMorphTest >> testStep [
	"Step survives a failing canvas."
	| shield |
	shield := DdInputShieldMorph new canvas: DdFailingPreviewContainerStub new; yourself.
	self shouldnt: [ shield step ] raise: Error

]
