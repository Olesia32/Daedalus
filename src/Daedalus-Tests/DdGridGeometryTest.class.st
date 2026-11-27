Class {
	#name : 'DdGridGeometryTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'fixtures' }
DdGridGeometryTest >> container [
	^ 0 @ 0 corner: 200 @ 100

]

{ #category : 'tests' }
DdGridGeometryTest >> testCellAtEntriesIn [
	"Existing cells."
	| found |
	found := DdGridGeometry cellAt: 50 @ 25 entries: self twoByTwo in: self container.
	self assert: found first equals: 1 @ 1.
	self assert: found second equals: (0 @ 0 corner: 100 @ 50).
	found := DdGridGeometry cellAt: 150 @ 25 entries: self twoByTwo in: self container.
	self assert: found first equals: 2 @ 1.
	found := DdGridGeometry cellAt: 50 @ 75 entries: self twoByTwo in: self container.
	self assert: found first equals: 1 @ 2.
	found := DdGridGeometry cellAt: 150 @ 75 entries: self twoByTwo in: self container.
	self assert: found first equals: 2 @ 2.
	self assert: found second equals: (100 @ 50 corner: 200 @ 100)

]

{ #category : 'tests' }
DdGridGeometryTest >> testEmptyGridIsOneWholeCell [
	| found |
	found := DdGridGeometry cellAt: 50 @ 50 entries: #(  ) in: self container.
	self assert: found first equals: 1 @ 1.
	self assert: found second equals: (3 @ 3 corner: 197 @ 97)

]

{ #category : 'tests' }
DdGridGeometryTest >> testEntriesSpanningManyColumnsGiveNoColumnExtent [
	| found |
	found := DdGridGeometry
		cellAt: 50 @ 25
		entries: { { 1 @ 1. 2 @ 1. (0 @ 0 corner: 200 @ 50) } }
		in: self container.
	self assert: found first equals: 1 @ 1.
	self assert: found second equals: (0 @ 0 corner: 200 @ 50)

]

{ #category : 'tests' }
DdGridGeometryTest >> testEntryCoveringIn [
	"Occupancy counts spans."
	| entries |
	entries := {
		{ 1 @ 1. 1 @ 1. (0 @ 0 corner: 10 @ 10) }.
		{ 1 @ 2. 2 @ 1. (0 @ 10 corner: 20 @ 20) } }.
	self assert: (DdGridGeometry entryCovering: 1 @ 1 in: entries) notNil.
	self assert: (DdGridGeometry entryCovering: 2 @ 2 in: entries) == entries last.
	self assert: (DdGridGeometry entryCovering: 3 @ 2 in: entries) isNil.
	self assert: (DdGridGeometry entryCovering: 2 @ 1 in: entries) isNil

]

{ #category : 'tests' }
DdGridGeometryTest >> testFarEdgeMeansANewColumnOrRow [
	| found |
	found := DdGridGeometry cellAt: 195 @ 25 entries: self twoByTwo in: self container.
	self assert: found first equals: 3 @ 1.
	self assert: found second equals: (194 @ 0 corner: 200 @ 50).
	found := DdGridGeometry cellAt: 50 @ 95 entries: self twoByTwo in: self container.
	self assert: found first equals: 1 @ 3.
	self assert: found second equals: (0 @ 94 corner: 100 @ 100).
	found := DdGridGeometry cellAt: 195 @ 95 entries: self twoByTwo in: self container.
	self assert: found first equals: 3 @ 3.
	self assert: found second equals: (194 @ 94 corner: 200 @ 100)

]

{ #category : 'tests' }
DdGridGeometryTest >> testGapBetweenTwoOccupiedColumnsIsReachable [
	"Columns 1 and 3 exist, column 2 does not - it must still be a real, reachable target."
	| entries found |
	entries := {
		{ 1 @ 1. 1 @ 1. (0 @ 0 corner: 60 @ 50) }.
		{ 3 @ 1. 1 @ 1. (120 @ 0 corner: 180 @ 50) } }.
	found := DdGridGeometry cellAt: 90 @ 25 entries: entries in: (0 @ 0 corner: 180 @ 50).
	self assert: found first equals: 2 @ 1.
	self assert: found second equals: (60 @ 0 corner: 120 @ 50)

]

{ #category : 'tests' }
DdGridGeometryTest >> testGapDetectionWorksForRowsToo [
	| entries found |
	entries := {
		{ 1 @ 1. 1 @ 1. (0 @ 0 corner: 50 @ 40) }.
		{ 1 @ 3. 1 @ 1. (0 @ 100 corner: 50 @ 140) } }.
	found := DdGridGeometry cellAt: 25 @ 70 entries: entries in: (0 @ 0 corner: 50 @ 140).
	self assert: found first equals: 1 @ 2.
	self assert: found second equals: (0 @ 40 corner: 50 @ 100)

]

{ #category : 'tests' }
DdGridGeometryTest >> testSeveralMissingColumnsSplitTheGapEvenly [
	"Columns 1 and 4 exist; 2 and 3 are both empty and must each get their own reachable slot."
	| entries |
	entries := {
		{ 1 @ 1. 1 @ 1. (0 @ 0 corner: 30 @ 50) }.
		{ 4 @ 1. 1 @ 1. (90 @ 0 corner: 120 @ 50) } }.
	self
		assert: (DdGridGeometry cellAt: 45 @ 25 entries: entries in: (0 @ 0 corner: 120 @ 50)) first
		equals: 2 @ 1.
	self
		assert: (DdGridGeometry cellAt: 75 @ 25 entries: entries in: (0 @ 0 corner: 120 @ 50)) first
		equals: 3 @ 1

]

{ #category : 'fixtures' }
DdGridGeometryTest >> twoByTwo [
	^ {
		{ 1 @ 1. 1 @ 1. (0 @ 0 corner: 100 @ 50) }.
		{ 2 @ 1. 1 @ 1. (100 @ 0 corner: 200 @ 50) }.
		{ 1 @ 2. 1 @ 1. (0 @ 50 corner: 100 @ 100) }.
		{ 2 @ 2. 1 @ 1. (100 @ 50 corner: 200 @ 100) } }

]
