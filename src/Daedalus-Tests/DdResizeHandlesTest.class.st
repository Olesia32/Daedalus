Class {
	#name : 'DdResizeHandlesTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'private' }
DdResizeHandlesTest >> handleRectangle [
	^ 100 @ 50 corner: 200 @ 90

]

{ #category : 'tests' }
DdResizeHandlesTest >> testCornerAndEdgeSquaresSitWhereExpected [
	| squares |
	squares := DdResizeHandles rectanglesFor: self handleRectangle names: DdResizeHandles allHandleNames.
	self assert: (squares at: #topLeft) center equals: 100 @ 50.
	self assert: (squares at: #top) center equals: 150 @ 50.
	self assert: (squares at: #left) center equals: 100 @ 70.
	self assert: (squares at: #bottomLeft) center equals: 100 @ 90

]

{ #category : 'tests' }
DdResizeHandlesTest >> testHandleAtForNames [
	"Handle at finds only shown handles."
	self
		assert: (DdResizeHandles handleAt: 201 @ 71 for: self handleRectangle names: #( #right ))
		equals: #right.
	self assert: (DdResizeHandles handleAt: 150 @ 90 for: self handleRectangle names: #( #right )) isNil.
	self assert: (DdResizeHandles handleAt: 150 @ 70 for: self handleRectangle names: #( #right #bottom )) isNil

]

{ #category : 'tests' }
DdResizeHandlesTest >> testLeftAndTopHandlesMoveTheirOwnEdges [
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #left by: -30 @ 99 minExtent: 10 @ 10)
		equals: (70 @ 50 corner: 200 @ 90).
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #topLeft by: 20 @ 10 minExtent: 10 @ 10)
		equals: (120 @ 60 corner: 200 @ 90).
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #topRight by: 5 @ -5 minExtent: 10 @ 10)
		equals: (100 @ 45 corner: 205 @ 90)

]

{ #category : 'tests' }
DdResizeHandlesTest >> testLeftAndTopHandlesStopAtMinimum [
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #topLeft by: 500 @ 500 minExtent: 20 @ 15)
		equals: (180 @ 75 corner: 200 @ 90)

]

{ #category : 'tests' }
DdResizeHandlesTest >> testRectanglesForNames [
	"Handle squares sit on their edges."
	| squares |
	squares := DdResizeHandles
		rectanglesFor: self handleRectangle
		names: #( #right #bottom #bottomRight ).
	self assert: (squares at: #right) center equals: 200 @ 70.
	self assert: (squares at: #bottom) center equals: 150 @ 90.
	self assert: (squares at: #bottomRight) center equals: 200 @ 90.
	self assert: (squares at: #right) extent equals: DdResizeHandles handleSize asPoint

]

{ #category : 'tests' }
DdResizeHandlesTest >> testResizeNeverGoesBelowMinimum [
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #bottomRight by: -500 @ -500 minExtent: 20 @ 15)
		equals: (100 @ 50 corner: 120 @ 65)

]

{ #category : 'tests' }
DdResizeHandlesTest >> testResizedHandleByMinExtent [
	"Resize moves only the dragged edge."
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #right by: 30 @ 99 minExtent: 10 @ 10)
		equals: (100 @ 50 corner: 230 @ 90).
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #bottom by: 99 @ 20 minExtent: 10 @ 10)
		equals: (100 @ 50 corner: 200 @ 110).
	self
		assert: (DdResizeHandles resized: self handleRectangle handle: #bottomRight by: -20 @ 5 minExtent: 10 @ 10)
		equals: (100 @ 50 corner: 180 @ 95)

]
