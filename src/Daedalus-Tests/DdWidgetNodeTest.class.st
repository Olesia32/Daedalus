Class {
	#name : 'DdWidgetNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdWidgetNodeTest >> testNameAndKind [
	| node |
	node := (DdLayoutParser new parseMethodSource: self fixture) nodeAtPath: #( 2 ).
	self assert: node varName equals: #b.
	self assert: node isWidgetNode.
	self deny: node isContainerNode.
	self assert: node widgetNames asArray equals: #( #b ).
	self assert: node children isEmpty

]
