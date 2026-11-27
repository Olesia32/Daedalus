Class {
	#name : 'DdLayoutHistoryTest',
	#superclass : 'DdTestCase',
	#instVars : [
		'tmpClass',
		'history'
	],
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'private' }
DdLayoutHistoryTest >> change: aSource [
	tmpClass compile: aSource.
	history checkpoint

]

{ #category : 'private' }
DdLayoutHistoryTest >> layoutResult [
	^ tmpClass new defaultLayout

]

{ #category : 'running' }
DdLayoutHistoryTest >> setUp [
	super setUp.
	tmpClass := Object newAnonymousSubclass.
	tmpClass compile: 'defaultLayout ^ #one'.
	tmpClass compile: 'initializePresenters ^ #init1'.
	history := DdLayoutHistory forClass: tmpClass

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testCheckpoint [
	"Checkpoint without change records nothing."
	self deny: history checkpoint.
	self deny: history canUndo

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testDepthIsLimited [
	1 to: DdLayoutHistory maxDepth + 5 do: [ :i |
		self change: 'defaultLayout ^ ' , i printString ].
	self assert: history undoSize equals: DdLayoutHistory maxDepth

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testEditWithoutCheckpointIsNotLostByUndo [
	self change: 'defaultLayout ^ #two'.
	tmpClass compile: 'defaultLayout ^ #three'.
	history undo.
	self assert: self layoutResult equals: #two.
	history redo.
	self assert: self layoutResult equals: #three

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testNewChangeAfterUndoClearsRedo [
	self change: 'defaultLayout ^ #two'.
	history undo.
	self change: 'defaultLayout ^ #three'.
	self deny: history canRedo.
	history undo.
	self assert: self layoutResult equals: #one

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testRedo [
	"Redo reapplies undone change."
	self change: 'defaultLayout ^ #two'.
	history undo.
	self assert: history redo.
	self assert: self layoutResult equals: #two.
	self deny: history canRedo

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testUndo [
	"Undo restores previous source."
	self change: 'defaultLayout ^ #two'.
	self assert: self layoutResult equals: #two.
	self assert: history undo.
	self assert: self layoutResult equals: #one.
	self deny: history canUndo

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testUndoSize [
	"Undo covers both tracked methods in one step."
	tmpClass compile: 'initializePresenters ^ #init2'.
	tmpClass compile: 'defaultLayout ^ #two'.
	history checkpoint.
	self assert: history undoSize equals: 1.
	history undo.
	self assert: tmpClass new initializePresenters equals: #init1.
	self assert: self layoutResult equals: #one

]

{ #category : 'tests' }
DdLayoutHistoryTest >> testUndoWithNothingRecordedIsNoOp [
	self deny: history undo.
	self deny: history redo.
	self assert: self layoutResult equals: #one

]
