Class {
	#name : 'DdPropertyDescriptorTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-DataModel',
	#package : 'Daedalus-Tests',
	#tag : 'DataModel'
}

{ #category : 'tests' }
DdPropertyDescriptorTest >> testBuildPanelFor [
	"Every component of the palette gets both of its panels - its own properties and the style."
	DdWidgetRegistry all do: [ :each |
		| presenter descriptor |
		presenter := PresenterDecorator wrap: each presenterClass.
		descriptor := DdPropertyDescriptor forPresenter: presenter.
		self assert: (descriptor buildPanelFor: presenter) notNil description: each label.
		self assert: (descriptor buildStylePanelFor: presenter) notNil description: each label ]

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testButtonPanelCollectsTheLabelFirst [
	| descriptor properties |
	descriptor := DdButtonPropertyDescriptor new.
	descriptor buildPanelFor: (SpButtonPresenter new label: 'Save'; yourself).
	properties := descriptor collectPropertiesWithVarName: 'saveButton'.
	self assert: properties first selector equals: 'label:'.
	self assert: properties first value1 equals: 'Save'.
	self assert: (properties allSatisfy: [ :each | each varName = 'saveButton' ])

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testCollectPropertiesWithVarName [
	"Whatever the panel holds becomes changes of the variable it edits."
	DdWidgetRegistry all do: [ :each |
		| presenter descriptor properties |
		presenter := PresenterDecorator wrap: each presenterClass.
		descriptor := DdPropertyDescriptor forPresenter: presenter.
		descriptor buildPanelFor: presenter.
		properties := descriptor collectPropertiesWithVarName: 'widget'.
		self assert: properties notEmpty description: each label.
		self assert: (properties allSatisfy: [ :property | property varName = 'widget' ]) description: each label ]

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testForPresenter [
	"Unknown presenter has no descriptor."
	self assert: (DdPropertyDescriptor forPresenter: SpPresenter new) isNil

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testGroupPanelCollectsTitleAndFrame [
	"showTitle: and showFrame: are written only once their check boxes were changed."

	| presenter descriptor selectors |
	presenter := PresenterDecorator wrap: RadioGroupPresenter.
	descriptor := DdPropertyDescriptor forPresenter: presenter.
	descriptor buildPanelFor: presenter.
	selectors := [
		(descriptor collectPropertiesWithVarName: 'group')
			select: [ :each | each respondsTo: #selector ]
			thenCollect: [ :each | each selector ] ].
	self deny: (selectors value includes: 'showTitle:').
	self deny: (selectors value includes: 'showFrame:').
	(descriptor instVarNamed: #showTitleCheckbox) state: true.
	(descriptor instVarNamed: #showFrameCheckbox) state: true.
	self assert: (selectors value includes: 'showTitle:').
	self assert: (selectors value includes: 'showFrame:')

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testListPanelCollectsTheItems [
	| descriptor properties items |
	descriptor := DdListPropertyDescriptor new.
	descriptor buildPanelFor: (SpListPresenter new items: #( 'one' 'two' ); yourself).
	properties := descriptor collectPropertiesWithVarName: 'list'.
	items := properties detect: [ :each | (each respondsTo: #selector) and: [ each selector = 'items:' ] ].
	self assert: items value1 asArray equals: #( 'one' 'two' )

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testPlainSpecPresentersGetTheirDescriptor [
	self assert: (DdPropertyDescriptor forPresenter: SpButtonPresenter new) class equals: DdButtonPropertyDescriptor.
	self assert: (DdPropertyDescriptor forPresenter: SpLabelPresenter new) class equals: DdLabelPropertyDescriptor.
	self assert: (DdPropertyDescriptor forPresenter: SpCheckBoxPresenter new) class equals: DdCheckboxPropertyDescriptor.
	self assert: (DdPropertyDescriptor forPresenter: SpListPresenter new) class equals: DdListPropertyDescriptor.
	self assert: (DdPropertyDescriptor forPresenter: SpTextPresenter new) class equals: DdTextAreaPropertyDescriptor

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testTableIsRecognised [
	self
		assert: (DdPropertyDescriptor forPresenter: SpTablePresenter new) class
		equals: DdTablePropertyDescriptor

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testTablePanelWritesItsColumns [
	"The columns are rewritten as a whole: first remove them all, then add one per row of the list."
	| descriptor properties |
	descriptor := DdPropertyDescriptor forPresenter: SpTablePresenter new.
	descriptor buildPanelFor: SpTablePresenter new.
	(descriptor instVarNamed: 'columnLabelInput') text: 'Name'.
	(descriptor instVarNamed: 'columnKeyInput') text: 'name'.
	descriptor addColumn.
	properties := descriptor collectPropertiesWithVarName: 'table'.
	self assert: (properties first isKindOf: DdUnaryProperties).
	self assert: (properties anySatisfy: [ :each | each isKindOf: DdTableColumnProperties ])

]

{ #category : 'tests' }
DdPropertyDescriptorTest >> testWrappedLibraryComponentIsRecognised [
	self
		assert: (DdPropertyDescriptor forPresenter: (PresenterDecorator wrap: RadioGroupPresenter)) class
		equals: DdRadioGroupPropertyDescriptor

]
