Class {
	#name : 'DdInitializeCodeBuilderTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-Services',
	#package : 'Daedalus-Tests',
	#tag : 'Services'
}

{ #category : 'tests' }
DdInitializeCodeBuilderTest >> testPatchesTheExistingMethod [
	| code |
	code := (DdInitializeCodeBuilder new
		         presenterClass: self presenterClass
		         properties: {
				         (DdKeywordProperties new varName: 'a'; selector: 'label:'; value: 'Alpha'; yourself).
				         (DdUnaryProperties new varName: 'b'; selector: 'bold'; yourself) }) generate.
	self assert: (code beginsWith: 'initializePresenters').
	self assert: (code includesSubstring: 'a label: ''Alpha''').
	self deny: (code includesSubstring: 'a label: ''a''').
	self assert: (code includesSubstring: 'b bold')

]

{ #category : 'tests' }
DdInitializeCodeBuilderTest >> testWithoutTheMethodStartsFromTheSuperCall [
	| code |
	code := (DdInitializeCodeBuilder new
		         presenterClass: SpPresenter newAnonymousSubclass
		         properties: #(  )) generate.
	self assert: (code beginsWith: 'initializePresenters').
	self assert: (code includesSubstring: 'super initializePresenters')

]
