Class {
	#name : 'DdFormSpecImporterTest',
	#superclass : 'TestCase',
	#instVars : [
		'targetClass'
	],
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'helpers' }
DdFormSpecImporterTest >> assert: aSource writes: firstString before: secondString [

	| first second |
	first := aSource indexOfSubCollection: firstString.
	second := aSource indexOfSubCollection: secondString.
	self assert: first > 0.
	self assert: second > 0.
	self assert: first < second

]

{ #category : 'helpers' }
DdFormSpecImporterTest >> fixtures [
	"The Gemini answers kept in slice AI-1."

	^ DdFormSpecLayoutBuilderTest new

]

{ #category : 'helpers' }
DdFormSpecImporterTest >> import: aJsonString [

	^ DdFormSpecImporter
		  importInto: targetClass
		  from: (STONJSON fromString: aJsonString)

]

{ #category : 'helpers' }
DdFormSpecImporterTest >> initSource [

	^ (targetClass >> #initializePresenters) sourceCode

]

{ #category : 'helpers' }
DdFormSpecImporterTest >> noticesFor: aJsonString [

	| builder |
	builder := DdFormSpecLayoutBuilder new.
	builder sourceFor: (STONJSON fromString: aJsonString).
	^ builder notices

]

{ #category : 'helpers' }
DdFormSpecImporterTest >> problemsFor: aJsonString [

	[ DdFormSpecLayoutBuilder sourceFor: (STONJSON fromString: aJsonString) ]
		on: DdFormSpecError
		do: [ :error | ^ error problems ].
	self fail: 'expected the description to be rejected'.
	^ #(  )

]

{ #category : 'running' }
DdFormSpecImporterTest >> setUp [

	super setUp.
	(Smalltalk globals at: #DdFormSpecImportTarget ifAbsent: [ nil ])
		ifNotNil: [ :old | old removeFromSystem ].
		targetClass := (SpPresenter << #DdFormSpecImportTarget)
		               package: 'Daedalus-Tests';
		               install

]

{ #category : 'running' }
DdFormSpecImporterTest >> tearDown [

	targetClass ifNotNil: [ targetClass removeFromSystem ].
	super tearDown

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testCheckboxGroupSelection [

	self import:
		'{"version":2,"root":{"layout":"box","children":[{"widget":"checkboxGroup","name":"hobbies","props":{"items":["a","b","c"],"selected":[2,3]}}]}}'.
	self assert: (self initSource includesSubstring: 'hobbies selectedIndexes:')

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testDefaultLayoutParsesBack [

	self import: self fixtures contactsPanedJson.
	self
		assert: (DdLayoutEditor forClass: targetClass) root class
		equals: DdPanedNode.
	self
		assert: (DdLayoutEditor forClass: targetClass) root widgetNames size
		equals: 13

]

{ #category : 'tests - editing' }
DdFormSpecImporterTest >> testEditKeepsVariablesAndCode [
	"Import, export, change the description the way a model would, import again: the title
	keeps its variable and line (only its text changes), the removed button leaves the layout,
	the new one gets a variable."

	| description root children title source |
	self import: self fixtures registrationFormJson.
	description := DdFormSpecExporter descriptionOf: targetClass.
	root := description at: 'root'.
	children := (root at: 'children') asOrderedCollection.
	title := children first.
	(title at: 'props') at: 'text' put: 'New title'.
	children removeLast.
	children add: (Dictionary newFrom: {
				 ('widget' -> 'button').
				 ('name' -> 'sendButton') }).
	root at: 'children' put: children asArray.
	DdFormSpecImporter importInto: targetClass from: description.
	source := self initSource.
	self assert: (source allRangesOfSubstring: 'titleLabel :=') size equals: 1.
	self assert: (source includesSubstring: 'titleLabel label: ''New title''').
	self assert: ((targetClass instVarNames collect: [ :each | each asString ]) includes:
			 'sendButton').
	self deny: ((targetClass instVarNames collect: [ :each | each asString ]) includes:
			 'titleLabel2').
	self assert: ((targetClass >> #defaultLayout) sourceCode includesSubstring: 'sendButton').
	self deny: ((targetClass >> #defaultLayout) sourceCode includesSubstring: 'registerButton')

]

{ #category : 'tests - nothing changes' }
DdFormSpecImporterTest >> testExistingVariableIsRefused [
	"Kept under its old name so loading this file replaces it; the rule is now: renamed."

	targetClass addInstVarNamed: 'titleLabel'.
	self import: self fixtures registrationFormJson.
	self assert: ((targetClass instVarNames collect: [ :each | each asString ]) includes:
			 'titleLabel2').
	self assert: ((targetClass >> #defaultLayout) sourceCode includesSubstring: 'titleLabel2').
	self deny: ((targetClass >> #defaultLayout) sourceCode includesSubstring: 'add: titleLabel expand')

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testExportReadsBackTheSameLayout [
	"Import, export, build again: the same defaultLayout. The export and the import speak the
	same format."

	| exported again |
	self import: self fixtures registrationFormJson.
	exported := DdFormSpecExporter descriptionOf: targetClass.
	again := DdFormSpecLayoutBuilder sourceFor: exported.
	self
		assert: (DdLayoutEditor on: again) source
		equals: (DdLayoutEditor forClass: targetClass) source

]

{ #category : 'tests - editing' }
DdFormSpecImporterTest >> testGeneratorAcceptsWidgetsTheClassHas [
	"The bug of DdTestPresenter: an other widget in the answer was refused by the generator's
	check although the import would keep it."

	| answer fake generator |
	targetClass addInstVarNamed: 'picker'.
	targetClass compile: 'initializePresenters
	picker := self newDropList'.
	answer := '{"version":2,"root":{"layout":"box","children":[{"widget":"other","name":"picker"},{"widget":"label","name":"title","props":{"text":"Hi"}}]}}'.
	fake := DdFakeLlmClient new answers: { answer }.
	generator := DdFormSpecGenerator new
		             client: fake;
		             targetClass: targetClass;
		             yourself.
	generator descriptionFor: 'add a title' current: nil.
	self assert: generator attempts equals: 1

]

{ #category : 'tests' }
DdFormSpecImporterTest >> testImportIntoFrom [
	"Imports login form."
	self import: self fixtures loginFormJson.
	self assert: (targetClass includesSelector: #defaultLayout)

]

{ #category : 'tests' }
DdFormSpecImporterTest >> testImportsContactsPaned [
	self import: self fixtures contactsPanedJson.
	self assert: (targetClass includesSelector: #defaultLayout)

]

{ #category : 'tests' }
DdFormSpecImporterTest >> testImportsRegistrationForm [
	self import: self fixtures registrationFormJson.
	self assert: (targetClass includesSelector: #defaultLayout)

]

{ #category : 'tests' }
DdFormSpecImporterTest >> testImportsReminderSettings [
	self import: self fixtures reminderSettingsJson.
	self assert: (targetClass includesSelector: #defaultLayout)

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testItemsBeforeSelection [

	self import: self fixtures reminderSettingsJson.
	self
		assert: self initSource
		writes: 'soundComboBox items:'
		before: 'soundComboBox selectIndex:'.
	self
		assert: self initSource
		writes: 'repeatRadioGroup items:'
		before: 'repeatRadioGroup itemSelected:'

]

{ #category : 'tests - nothing changes' }
DdFormSpecImporterTest >> testNothingChangesOnProblems [

	self
		should: [
			self import:
				'{"version":2,"root":{"layout":"box","children":[{"widget":"button","name":"ok"},{"widget":"spinner","name":"spin"}]}}' ]
		raise: DdFormSpecError.
	self assert: targetClass instVarNames isEmpty.
	self deny: (targetClass includesSelector: #defaultLayout).
	self deny: (targetClass includesSelector: #initializePresenters)

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testPropertiesAreWritten [

	| source |
	self import: self fixtures registrationFormJson.
	source := self initSource.
	"a label written with label instead of text still becomes label:"
	self assert: (source includesSubstring: 'titleLabel label:').
	self assert: (source includesSubstring: 'nameInput placeholder:').
	self assert: (source includesSubstring: 'genderGroup items:').
	self assert: (source includesSubstring: 'hobby1 label:')

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testRegistrationFormBecomesVariables [

	self import: self fixtures registrationFormJson.
	self
		assert: (targetClass instVarNames collect: [ :each | each asString ]) asSet
		equals: #( 'titleLabel' 'nameInput' 'emailInput' 'genderLabel' 'genderGroup' 'hobbyLabel'
			   'hobby1' 'hobby2' 'hobby3' 'hobby4' 'termsCheckbox' 'registerButton' ) asSet.
	self assert: (self initSource includesSubstring: 'PresenterDecorator wrap: SpLabelPresenter').
	self assert: (self initSource includesSubstring: 'PresenterDecorator wrap: RadioGroupPresenter')

]

{ #category : 'tests - nothing changes' }
DdFormSpecImporterTest >> testRenamingIsANotice [

	| builder |
	targetClass addInstVarNamed: 'titleLabel'.
	builder := self import: self fixtures registrationFormJson.
	self assert: (builder notices anySatisfy: [ :each | each includesSubstring: 'titleLabel2' ])

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testStyleIsWritten [

	self import:
		'{"version":2,"root":{"layout":"box","children":[{"widget":"button","name":"ok","props":{"label":"OK"},"style":{"fontSize":14,"bold":true}}]}}'.
	self assert: (self initSource includesSubstring: 'ok fontSize: 14').
	self assert: (self initSource includesSubstring: 'ok bold')

]

{ #category : 'tests - props' }
DdFormSpecImporterTest >> testUnknownPropertyIsAProblem [

	| problems |
	problems := self problemsFor:
		            '{"version":2,"root":{"layout":"box","children":[{"widget":"label","name":"title","props":{"items":["x"]}}]}}'.
	self assert: (problems anySatisfy: [ :each | each includesSubstring: 'items' ])

]

{ #category : 'tests - import' }
DdFormSpecImporterTest >> testVariablesInDocumentOrder [

	self import: self fixtures registrationFormJson.
	self assert: self initSource writes: 'titleLabel :=' before: 'registerButton :='

]

{ #category : 'tests - props' }
DdFormSpecImporterTest >> testWrongValueIsAProblem [

	| problems |
	problems := self problemsFor:
		            '{"version":2,"root":{"layout":"box","children":[
{"widget":"checkbox","name":"agree","props":{"checked":"yes"}},
{"widget":"radioGroup","name":"gender","props":{"items":["a","b"],"selected":3}}]}}'.
	self assert: (problems anySatisfy: [ :each | each includesSubstring: 'checked' ]).
	self assert: (problems anySatisfy: [ :each | each includesSubstring: 'selected' ])

]
