Class {
	#name : 'DdGridResizeSnapperTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdGridResizeSnapperTest >> testCellsForHandle [
	"Cells start from the nodes own place."
	| snapper cells |
	snapper := DdGridResizeSnapper geometry: self threeColumnGeometry node: (self twoInARow nodeAt: #( 2 )).
	cells := snapper cellsFor: (110 @ 0 corner: 320 @ 40) handle: #right.
	self assert: cells first equals: 2 @ 1.
	self assert: cells second equals: 2 @ 1

]

{ #category : 'tests' }
DdGridResizeSnapperTest >> testPreviewForHandle [
	"Snapper preview marks a taken area."
	| editor snapper preview |
	editor := self twoInARow.
	snapper := DdGridResizeSnapper geometry: self threeColumnGeometry node: (editor nodeAt: #( 1 )).
	preview := snapper previewFor: (0 @ 0 corner: 100 @ 80) handle: #bottom.
	self assert: preview first equals: (0 @ 0 corner: 100 @ 90).
	self assert: preview second.
	preview := snapper previewFor: (0 @ 0 corner: 200 @ 40) handle: #right.
	self assert: preview first equals: (0 @ 0 corner: 210 @ 40).
	self deny: preview second

]
