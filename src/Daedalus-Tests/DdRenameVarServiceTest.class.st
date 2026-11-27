Class {
	#name : 'DdRenameVarServiceTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-Services',
	#package : 'Daedalus-Tests',
	#tag : 'Services'
}

{ #category : 'tests' }
DdRenameVarServiceTest >> testMissingOrTakenNamesAreLeftAlone [
	| before |
	before := self presenterClass instVarNames copy.
	DdRenameVarService new renameIn: self presenterClass from: 'nobody' to: 'somebody'.
	DdRenameVarService new renameIn: self presenterClass from: 'a' to: 'b'.
	self assert: self presenterClass instVarNames equals: before

]

{ #category : 'tests' }
DdRenameVarServiceTest >> testRenameInFromTo [
	"Renames the variable and its uses."
	DdRenameVarService new renameIn: self presenterClass from: 'a' to: 'okButton'.
	self assert: (self presenterClass instVarNames includes: #okButton).
	self deny: (self presenterClass instVarNames includes: #a).
	self assert: ((self presenterClass >> #defaultLayout) sourceCode includesSubstring: 'add: okButton expand: false').
	self assert: ((self presenterClass >> #initializePresenters) sourceCode includesSubstring: 'okButton := self newButton')

]
