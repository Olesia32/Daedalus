Class {
	#name : 'DdAiPanelPresenterTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'helpers' }
DdAiPanelPresenterTest >> panel [
	^ DdAiPanelPresenter forDesigner: (DdDesignerPresenter onPresenter: self presenterClass)

]

{ #category : 'helpers' }
DdAiPanelPresenterTest >> statusOf: aPanel [
	^ (aPanel instVarNamed: 'statusText') text asString

]

{ #category : 'tests' }
DdAiPanelPresenterTest >> testApplyNote [
	"What the panel does with the model's answer: import it, refresh the designer, say how it went."
	| panel |
	panel := self panel.
	panel apply: (STONJSON fromString: DdFormSpecLayoutBuilderTest new loginFormJson) note: 'Done.'.
	self assert: ((self presenterClass >> #defaultLayout) sourceCode includesSubstring: 'loginButton').
	self assert: ((self statusOf: panel) beginsWith: 'Done.')

]

{ #category : 'tests' }
DdAiPanelPresenterTest >> testApplyingABadDescriptionChangesNothing [
	| panel before |
	panel := self panel.
	before := (self presenterClass >> #defaultLayout) sourceCode.
	panel apply: (Dictionary newFrom: { 'version' -> 1 }) note: 'Done.'.
	self assert: ((self statusOf: panel) includesSubstring: 'problem').
	self assert: (self presenterClass >> #defaultLayout) sourceCode equals: before

]

{ #category : 'tests' }
DdAiPanelPresenterTest >> testBusy [
	| panel |
	panel := self panel.
	panel busy: true.
	self deny: (panel instVarNamed: 'generateButton') isEnabled.
	panel busy: false.
	self assert: (panel instVarNamed: 'generateButton') isEnabled

]

{ #category : 'tests' }
DdAiPanelPresenterTest >> testCurrentDescription [
	"The form in the designer is changed, unless a new form is asked for."
	| panel description |
	panel := self panel.
	description := panel currentDescription.
	self assert: ((description at: 'root') at: 'children') size equals: 3.
	(panel instVarNamed: 'newFormCheckBox') state: true.
	self assert: panel currentDescription isNil

]

{ #category : 'tests' }
DdAiPanelPresenterTest >> testGenerate [
	"An empty request goes nowhere: the panel asks for a description instead."
	| panel |
	panel := self panel.
	panel generate.
	self assert: (self statusOf: panel) equals: 'Describe the form first.'

]

{ #category : 'tests' }
DdAiPanelPresenterTest >> testRefreshSummary [
	| panel |
	panel := self panel.
	panel refreshSummary.
	self assert: (panel instVarNamed: 'summaryLabel') label equals: DdAiSettings summary

]
