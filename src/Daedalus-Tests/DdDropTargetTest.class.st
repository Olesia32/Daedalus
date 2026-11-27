Class {
	#name : 'DdDropTargetTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdDropTargetTest >> testKindsOfTarget [
	| atIndex inCell atPoint |
	atIndex := DdDropTarget new containerPath: #( 1 ); index: 2; yourself.
	self deny: atIndex isCellTarget.
	self deny: atIndex isPointTarget.
	self deny: atIndex isSwap.
	self deny: atIndex isNoOp.
	inCell := DdDropTarget new containerPath: #(  ); cell: 2 @ 1; swapWithPath: #( 3 ); yourself.
	self assert: inCell isCellTarget.
	self assert: inCell isSwap.
	atPoint := DdDropTarget new containerPath: #(  ); point: 5 @ 6; yourself.
	self assert: atPoint isPointTarget.
	self deny: atPoint isCellTarget

]

{ #category : 'tests' }
DdDropTargetTest >> testPrintsWhereItDrops [
	self
		assert: (DdDropTarget new containerPath: #( 1 ); index: 2; yourself) printString
		equals: 'DropTarget into #(1) at 2'.
	self
		assert: (DdDropTarget new containerPath: #(  ); cell: 2 @ 1; yourself) printString
		equals: 'DropTarget into #() cell (2@1)'

]
