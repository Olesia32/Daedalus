Class {
	#name : 'DdWidgetRegistryTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-DataModel',
	#package : 'Daedalus-Tests',
	#tag : 'DataModel'
}

{ #category : 'tests' }
DdWidgetRegistryTest >> testAll [
	"Every entry has a property panel."
	"What the palette adds, the property panel must be able to edit."
	DdWidgetRegistry all do: [ :each |
		self
			assert: (DdPropertyDescriptor forPresenter: (PresenterDecorator wrap: each presenterClass)) notNil
			description: each label ]

]

{ #category : 'tests' }
DdWidgetRegistryTest >> testEveryEntryIsAPresenterWithItsOwnLabel [
	| all |
	all := DdWidgetRegistry all.
	self assert: all size equals: 13.
	self assert: (all collect: [ :each | each label ]) asSet size equals: all size.
	all do: [ :each |
		self assert: (each presenterClass inheritsFrom: SpAbstractPresenter) description: each label ]

]
