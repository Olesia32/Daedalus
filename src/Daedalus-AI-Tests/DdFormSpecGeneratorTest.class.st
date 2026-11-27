Class {
	#name : 'DdFormSpecGeneratorTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'helpers' }
DdFormSpecGeneratorTest >> generatorAnswering: aCollection [
	^ DdFormSpecGenerator new client: (DdFakeLlmClient new answers: aCollection)

]

{ #category : 'helpers' }
DdFormSpecGeneratorTest >> invalidAnswer [
	^ '{"version":1,"root":{"layout":"box","children":[{"widget":"spinner","name":"spin"}]}}'

]

{ #category : 'tests - generator' }
DdFormSpecGeneratorTest >> testAnswerThatIsNotJson [

	| fake generator |
	fake := DdFakeLlmClient new answers: {
			        'Sure, here is your form.'.
			        self validAnswer }.
	generator := DdFormSpecGenerator new client: fake.
	generator descriptionFor: 'a login form'.
	self assert: generator attempts equals: 2.
	self assert: (fake conversations second last value includesSubstring: 'not valid JSON')

]

{ #category : 'tests - generator' }
DdFormSpecGeneratorTest >> testDescriptionFor [
	"Gives up after the repair."

	| fake |
	fake := DdFakeLlmClient new answers: {
			        self invalidAnswer.
			        self invalidAnswer }.
	self
		should: [ (DdFormSpecGenerator new client: fake) descriptionFor: 'a login form' ]
		raise: DdFormSpecError.
	self assert: fake conversations size equals: 2

]

{ #category : 'tests - generator' }
DdFormSpecGeneratorTest >> testDescriptionForCurrent [
	"Edit sends the current form."

	| fake |
	fake := DdFakeLlmClient new answers: { self validAnswer }.
	(DdFormSpecGenerator new client: fake)
		descriptionFor: 'add a Forgot password button'
		current: (STONJSON fromString: self validAnswer).
	self assert: (fake conversations first first value includesSubstring: 'The current form').
	self assert: (fake conversations first first value includesSubstring: 'loginButton').
	self assert: (fake conversations first first value includesSubstring: 'Forgot password')

]

{ #category : 'tests' }
DdFormSpecGeneratorTest >> testFencedAnswerNeedsNoRepair [

	| fake generator |
	fake := DdFakeLlmClient new answers:
		        { ('```json' , String cr , DdFormSpecLayoutBuilderTest new loginFormJson , String cr
		         , '```') }.
	generator := DdFormSpecGenerator new client: fake.
	generator descriptionFor: 'a login form'.
	self assert: generator attempts equals: 1

]

{ #category : 'tests' }
DdFormSpecGeneratorTest >> testJsonPartOf [
	"Json part drops code fences."

	| answer |
	answer := 'Here is your form:' , String cr , '```json' , String cr , '{"a":{"b":1}}'
	          , String cr , '```'.
	self assert: (DdFormSpecGenerator jsonPartOf: answer) equals: '{"a":{"b":1}}'.
	self assert: (DdFormSpecGenerator jsonPartOf: 'no json here') equals: 'no json here'

]

{ #category : 'tests - generator' }
DdFormSpecGeneratorTest >> testProblemsGoBackOnce [

	| fake generator second |
	fake := DdFakeLlmClient new answers: {
			        self invalidAnswer.
			        self validAnswer }.
	generator := DdFormSpecGenerator new client: fake.
	generator descriptionFor: 'a login form'.
	self assert: generator attempts equals: 2.
	second := fake conversations second.
	self assert: second size equals: 3.
	self assert: second second key equals: #model.
	self assert: (second last value includesSubstring: 'spinner')

]

{ #category : 'tests - generator' }
DdFormSpecGeneratorTest >> testValidAnswerFirstTime [

	| generator description |
	generator := self generatorAnswering: { self validAnswer }.
	description := generator descriptionFor: 'a login form'.
	self assert: description isDictionary.
	self assert: generator attempts equals: 1

]

{ #category : 'helpers' }
DdFormSpecGeneratorTest >> validAnswer [
	^ DdFormSpecLayoutBuilderTest new loginFormJson

]
