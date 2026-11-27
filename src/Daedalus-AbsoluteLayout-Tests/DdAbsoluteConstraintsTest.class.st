Class {
	#name : 'DdAbsoluteConstraintsTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AbsoluteLayout-Tests',
	#package : 'Daedalus-AbsoluteLayout-Tests'
}

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testBounds [
	"Bounds sets position and extent."

	| constraints |
	constraints := DdAbsoluteConstraints bounds: (5 @ 6 corner: 15 @ 26).
	self assert: constraints position equals: 5 @ 6.
	self assert: constraints extent equals: 10 @ 20.
	self assert: constraints bounds equals: (5 @ 6 corner: 15 @ 26)

]

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testDefaults [
	| constraints |
	constraints := DdAbsoluteConstraints new.
	self assert: constraints position equals: 0 @ 0.
	self assert: constraints extent isNil.
	self deny: constraints hasExtent.
	self assert: constraints bounds isNil.
	self assert: constraints spec equals: #defaultLayout

]

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testHasExtent [
	"Extent can be reset to nil."
	| constraints |
	constraints := DdAbsoluteConstraints atPoint: 0 @ 0 extent: 10 @ 10.
	constraints extent: nil.
	self deny: constraints hasExtent

]

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testMoveBy [
	| constraints |
	constraints := DdAbsoluteConstraints atPoint: 10 @ 20.
	constraints moveBy: 5 @ -5.
	self assert: constraints position equals: 15 @ 15

]

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testNegativeExtentIsRejected [
	| constraints |
	constraints := DdAbsoluteConstraints new.
	self should: [ constraints extent: -1 @ 10 ] raise: Error.
	self should: [ constraints extent: 10 @ -1 ] raise: Error

]

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testNumbersAreConvertedToPoints [
	| constraints |
	constraints := DdAbsoluteConstraints new.
	constraints position: 7.
	constraints extent: 3.
	self assert: constraints position equals: 7 @ 7.
	self assert: constraints extent equals: 3 @ 3

]

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testPositionAndExtent [
	| constraints |
	constraints := DdAbsoluteConstraints
		               atPoint: 10 @ 20
		               extent: 100 @ 30.
	self assert: constraints position equals: 10 @ 20.
	self assert: constraints extent equals: 100 @ 30.
	self assert: constraints left equals: 10.
	self assert: constraints top equals: 20.
	self assert: constraints width equals: 100.
	self assert: constraints height equals: 30.
	self assert: constraints right equals: 110.
	self assert: constraints bottom equals: 50

]

{ #category : 'tests' }
DdAbsoluteConstraintsTest >> testWithoutExtentSizeQueriesAnswerNil [
	| constraints |
	constraints := DdAbsoluteConstraints atPoint: 10 @ 20.
	self assert: constraints width isNil.
	self assert: constraints height isNil.
	self assert: constraints right isNil.
	self assert: constraints bottom isNil

]
