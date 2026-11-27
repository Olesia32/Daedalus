Class {
	#name : 'DdConstraintPropertyTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdConstraintPropertyTest >> testEachKindChecksItsValues [
	| expand padding cell align |
	expand := DdConstraintProperty key: #expand label: 'Expand' kind: #boolean default: true.
	expand validate: false.
	self should: [ expand validate: 1 ] raise: Error.
	padding := DdConstraintProperty key: #padding label: 'Padding' kind: #number default: 0.
	padding validate: 3.
	self should: [ padding validate: -3 ] raise: Error.
	cell := DdConstraintProperty key: #cell label: 'Cell' kind: #point default: 1 @ 1.
	cell validate: 2 @ 3.
	self should: [ cell validate: 2.5 @ 1 ] raise: Error.
	self should: [ cell validate: 3 ] raise: Error.
	align := DdConstraintProperty
		         key: #hAlign
		         label: 'Horizontal'
		         choices: #( #start #center #end )
		         default: #center.
	align validate: #end.
	self should: [ align validate: #left ] raise: Error

]

{ #category : 'tests' }
DdConstraintPropertyTest >> testEmptyIsAllowedOnlyWithoutADefault [
	self
		should: [ (DdConstraintProperty key: #expand label: 'Expand' kind: #boolean default: true) validate: nil ]
		raise: Error.
	(DdConstraintProperty key: #height label: 'Height' kind: #number default: nil) validate: nil

]

{ #category : 'tests' }
DdConstraintPropertyTest >> testValidate [
	"The error names the constraint, so the panel can show it as it is."
	| padding message |
	padding := DdConstraintProperty key: #padding label: 'Padding' kind: #number default: 0.
	message := [ padding validate: -1. nil ] on: Error do: [ :error | error messageText ].
	self assert: (message includesSubstring: 'Padding')

]
