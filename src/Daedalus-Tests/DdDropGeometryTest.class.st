Class {
	#name : 'DdDropGeometryTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'fixtures' }
DdDropGeometryTest >> stackedRectangles [
	^ {
		  (0 @ 0 corner: 100 @ 40).
		  (0 @ 50 corner: 100 @ 90).
		  (0 @ 100 corner: 100 @ 140) }

]

{ #category : 'tests' }
DdDropGeometryTest >> testEmptyContainerIsOutlinedWhole [
	self
		assert: (DdDropGeometry
				 indicatorAt: 1
				 among: #(  )
				 in: (0 @ 0 corner: 100 @ 100)
				 horizontal: false)
		equals: (3 @ 3 corner: 97 @ 97)

]

{ #category : 'tests' }
DdDropGeometryTest >> testIndexAtAmongHorizontal [
	"Index in horizontal row."
	| rects |
	rects := {
		         (0 @ 0 corner: 40 @ 100).
		         (50 @ 0 corner: 90 @ 100) }.
	self
		assert:
		(DdDropGeometry indexAt: 10 @ 50 among: rects horizontal: true)
		equals: 1.
	self
		assert:
		(DdDropGeometry indexAt: 45 @ 50 among: rects horizontal: true)
		equals: 2.
	self
		assert:
		(DdDropGeometry indexAt: 95 @ 50 among: rects horizontal: true)
		equals: 3

]

{ #category : 'tests' }
DdDropGeometryTest >> testIndexInVerticalStack [
	| rects |
	rects := self stackedRectangles.
	self
		assert:
		(DdDropGeometry indexAt: 50 @ 10 among: rects horizontal: false)
		equals: 1.
	self
		assert:
		(DdDropGeometry indexAt: 50 @ 45 among: rects horizontal: false)
		equals: 2.
	self
		assert:
		(DdDropGeometry indexAt: 50 @ 95 among: rects horizontal: false)
		equals: 3.
	self
		assert:
		(DdDropGeometry indexAt: 50 @ 130 among: rects horizontal: false)
		equals: 4

]

{ #category : 'tests' }
DdDropGeometryTest >> testIndicatorAtAmongInHorizontal [
	"Indicator in horizontal row."
	| rects |
	rects := {
		         (0 @ 0 corner: 40 @ 100).
		         (50 @ 0 corner: 90 @ 100) }.
	self
		assert: (DdDropGeometry
				 indicatorAt: 2
				 among: rects
				 in: (0 @ 0 corner: 100 @ 100)
				 horizontal: true)
		equals: (44 @ 0 corner: 46 @ 100)

]

{ #category : 'tests' }
DdDropGeometryTest >> testIndicatorBetweenChildrenInVerticalStack [
	| container |
	container := 0 @ 0 corner: 100 @ 150.
	self
		assert: (DdDropGeometry
				 indicatorAt: 2
				 among: self stackedRectangles
				 in: container
				 horizontal: false)
		equals: (0 @ 44 corner: 100 @ 46).
	self
		assert: (DdDropGeometry
				 indicatorAt: 1
				 among: self stackedRectangles
				 in: container
				 horizontal: false)
		equals: (0 @ 0 corner: 100 @ 1).
	self
		assert: (DdDropGeometry
				 indicatorAt: 4
				 among: self stackedRectangles
				 in: container
				 horizontal: false)
		equals: (0 @ 139 corner: 100 @ 141)

]
