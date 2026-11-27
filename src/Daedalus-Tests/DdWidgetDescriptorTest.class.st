Class {
	#name : 'DdWidgetDescriptorTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-DataModel',
	#package : 'Daedalus-Tests',
	#tag : 'DataModel'
}

{ #category : 'tests' }
DdWidgetDescriptorTest >> testInitExpression [
	"Init expression wraps the presenter class."
	| descriptor |
	descriptor := DdWidgetDescriptor new label: 'Button' icon: nil presenter: SpButtonPresenter.
	self assert: descriptor label equals: 'Button'.
	self assert: descriptor initExpression equals: 'PresenterDecorator wrap: SpButtonPresenter'.
	self assert: (Smalltalk compiler evaluate: descriptor initExpression) notNil

]
