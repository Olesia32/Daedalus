Class {
	#name : 'DdLayoutPropertyTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdLayoutPropertyTest >> testAlignmentIsOneUnaryMessagePerChoice [
	| align receiver |
	align := DdLayoutProperty alignment: 'Horizontal' prefix: 'hAlign'.
	receiver := OCVariableNode named: 'layout'.
	self assert: align default equals: #none.
	self assert: align choices equals: #( #none #start #center #end ).
	self assert: (align messageFor: #none receiver: receiver) isNil.
	self assert: (align messageFor: #end receiver: receiver) selector equals: #hAlignEnd.
	self assert: align selectors asArray equals: #( #hAlignStart #hAlignCenter #hAlignEnd ).
	self should: [ align validate: #middle ] raise: Error

]

{ #category : 'tests' }
DdLayoutPropertyTest >> testFlagIsWrittenOnlyWhenItDiffersFromSpec [
	| flag receiver |
	flag := DdLayoutProperty flag: 'Homogeneous' on: #beHomogeneous off: #beNotHomogeneous default: true.
	receiver := OCVariableNode named: 'layout'.
	self assert: (flag messageFor: true receiver: receiver) isNil.
	self assert: (flag messageFor: false receiver: receiver) selector equals: #beNotHomogeneous.
	self assert: flag selectors asArray equals: #( #beHomogeneous #beNotHomogeneous ).
	self should: [ flag validate: 1 ] raise: Error

]

{ #category : 'tests' }
DdLayoutPropertyTest >> testFractionStaysBetweenZeroAndOne [
	| fraction |
	fraction := DdLayoutProperty fraction: 'Part' selector: #part:.
	fraction validate: 0; validate: 0.5; validate: 1.
	self should: [ fraction validate: 1.5 ] raise: Error

]

{ #category : 'tests' }
DdLayoutPropertyTest >> testIndexListAndText [
	| columns title |
	columns := DdLayoutProperty indexList: 'Expanding columns' selector: #column:expand:.
	self assert: columns default equals: #(  ).
	columns validate: #( 1 3 ).
	self should: [ columns validate: #( 0 ) ] raise: Error.
	title := DdLayoutProperty string: 'Title' selector: #label:.
	title validate: 'Group'.
	self should: [ title validate: 3 ] raise: Error

]

{ #category : 'tests' }
DdLayoutPropertyTest >> testMessageForReceiver [
	"Number is written as a keyword message."
	| spacing message |
	spacing := DdLayoutProperty number: 'Spacing' selector: #spacing:.
	message := spacing messageFor: 8 receiver: (OCVariableNode named: 'layout').
	self assert: message selector equals: #spacing:.
	self assert: message arguments first value equals: 8.
	self assert: (spacing messageFor: nil receiver: (OCVariableNode named: 'layout')) isNil

]

{ #category : 'tests' }
DdLayoutPropertyTest >> testNumberTakesWholeNumbersFromZero [
	| spacing |
	spacing := DdLayoutProperty number: 'Spacing' selector: #spacing:.
	spacing validate: 4; validate: 0; validate: nil.
	self should: [ spacing validate: -1 ] raise: Error.
	self should: [ spacing validate: 2.5 ] raise: Error.
	self should: [ spacing validate: 'four' ] raise: Error

]

{ #category : 'tests' }
DdLayoutPropertyTest >> testSliderTakesAFractionOrPixels [
	| slider |
	slider := DdLayoutProperty sliderPosition: 'Slider' selector: #positionOfSlider:.
	slider validate: 0.3; validate: 1; validate: 200.
	self should: [ slider validate: 0 ] raise: Error.
	self should: [ slider validate: 2.5 ] raise: Error

]

{ #category : 'tests' }
DdLayoutPropertyTest >> testValidate [
	"Empty means 'not in the code', so nil passes for every kind; anything else must fit the kind."
	{
		(DdLayoutProperty number: 'Spacing' selector: #spacing:).
		(DdLayoutProperty string: 'Title' selector: #label:).
		(DdLayoutProperty fraction: 'Part' selector: #part:).
		(DdLayoutProperty sliderPosition: 'Slider' selector: #positionOfSlider:) } do: [ :each |
		each validate: nil ].
	self should: [ (DdLayoutProperty number: 'Spacing' selector: #spacing:) validate: 'four' ] raise: Error

]
