Class {
	#name : 'DdFormSpecErrorTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'tests' }
DdFormSpecErrorTest >> testListsEveryProblem [
	| error |
	error := [ DdFormSpecError signalProblems: #( 'first' 'second' ) ]
		         on: DdFormSpecError
		         do: [ :each | each ].
	self assert: error problems equals: #( 'first' 'second' ).
	self assert: (error messageText includesSubstring: '2 problem(s)').
	self assert: (error messageText includesSubstring: 'second')

]

{ #category : 'tests' }
DdFormSpecErrorTest >> testWithoutProblemsTheListIsEmpty [
	self assert: DdFormSpecError new problems isEmpty

]
