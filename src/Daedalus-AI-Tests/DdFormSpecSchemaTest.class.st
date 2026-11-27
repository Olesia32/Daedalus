Class {
	#name : 'DdFormSpecSchemaTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'tests' }
DdFormSpecSchemaTest >> testChildLimitsFor [
	"Child limits."
	self assert: (DdFormSpecSchema childLimitsFor: 'paned') equals: #( 2 2 ).
	self assert: (DdFormSpecSchema childLimitsFor: 'scroll') equals: #( 1 1 ).
	self assert: (DdFormSpecSchema childLimitsFor: 'overlay') equals: #( 1 nil ).
	self assert: (DdFormSpecSchema childLimitsFor: 'box') isNil

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testContainerKindsAndTheirCode [
	self assert: (DdFormSpecSchema receiverFor: 'box' direction: 'horizontal') equals: 'SpBoxLayout newLeftToRight'.
	self assert: (DdFormSpecSchema receiverFor: 'box' direction: nil) equals: 'SpBoxLayout newTopToBottom'.
	self assert: (DdFormSpecSchema receiverFor: 'paned' direction: nil) equals: 'SpPanedLayout newLeftToRight'.
	self assert: (DdFormSpecSchema receiverFor: 'grid' direction: nil) equals: 'SpGridLayout new'.
	self assert: (DdFormSpecSchema receiverFor: 'nothing' direction: nil) isNil.
	self assert: (DdFormSpecSchema hasDirection: 'box').
	self deny: (DdFormSpecSchema hasDirection: 'grid')

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testEverySampleIsReadAsItsKind [
	DdFormSpecSchema kindsInOrder do: [ :kind |
		(DdFormSpecSchema directionsFor: kind) do: [ :direction |
			| node |
			node := DdLayoutParser new parseExpressionSource:
				        (DdFormSpecSchema sampleSourceFor: kind direction: direction).
			self assert: (DdFormSpecSchema kindOf: node) equals: kind ] ]

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testJsonKeyFor [
	"Property keys are made from the selectors."
	| grid |
	grid := DdLayoutParser new parseExpressionSource: 'SpGridLayout new yourself; yourself'.
	self
		assert: (grid layoutProperties collect: [ :each | DdFormSpecSchema jsonKeyFor: each ]) asArray
		equals: #( 'borderWidth' 'columnSpacing' 'rowSpacing' 'columnHomogeneous' 'rowHomogeneous'
			   'expandColumns' 'expandRows' )

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testJsonValue [
	"Values as json has them."
	self assert: (DdFormSpecSchema jsonValue: 2 @ 1) equals: #( 2 1 ).
	self assert: (DdFormSpecSchema jsonValue: #center) equals: 'center'.
	self assert: (DdFormSpecSchema jsonValue: { 1 @ 2 }) equals: #( #( 1 2 ) ).
	self assert: (DdFormSpecSchema jsonValue: 7) equals: 7

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testKindOf [
	self
		assert: (DdFormSpecSchema kindOf: (DdLayoutParser new parseExpressionSource: 'SpGridLayout new yourself; yourself'))
		equals: 'grid'.
	self assert: (DdFormSpecSchema kindOf: (DdLayoutParser new parseExpressionSource: 'self foo')) isNil

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testPropertyAliases [
	"The text of a label may be called label."
	self assert: ((DdFormSpecSchema propertyAliases at: 'label') at: 'label') equals: 'text'

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testTypeOfClassNamed [
	"Widget type of a presenter class."
	self assert: (DdFormSpecSchema typeOfClassNamed: #SpButtonPresenter) equals: 'button'.
	self assert: (DdFormSpecSchema typeOfClassNamed: #LabelPresenter) equals: 'label'.
	self assert: (DdFormSpecSchema typeOfClassNamed: #SpTextInputFieldPresenter) equals: 'textInput'.
	self assert: (DdFormSpecSchema typeOfClassNamed: #Object) equals: 'other'.
	self assert: (DdFormSpecSchema typeOfClassNamed: nil) equals: 'other'

]

{ #category : 'tests' }
DdFormSpecSchemaTest >> testWidgetProperties [
	"Every palette widget has a type and properties."
	| labels |
	labels := DdFormSpecLayoutBuilder widgetTypes values asSet.
	DdWidgetRegistry all do: [ :each | self assert: (labels includes: each label) description: each label ].
	self
		assert: DdFormSpecSchema widgetProperties keys asSet
		equals: DdFormSpecLayoutBuilder widgetTypes keys asSet

]
