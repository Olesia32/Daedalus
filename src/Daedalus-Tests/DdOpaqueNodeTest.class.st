Class {
	#name : 'DdOpaqueNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdOpaqueNodeTest >> testKeepsTheExpression [
	| node |
	node := (self parse: 'SpBoxLayout newTopToBottom add: (self foo); yourself') children first.
	self assert: node class equals: DdOpaqueNode.
	self assert: (node expression formattedCode includesSubstring: 'self foo').
	self deny: node isWidgetNode.
	self deny: node isContainerNode

]

{ #category : 'tests' }
DdOpaqueNodeTest >> testTreeLabel [
	"Label shows the code."
	| root |
	root := DdLayoutParser new parseMethodSource:
		        'defaultLayout
		^ SpBoxLayout newTopToBottom
		add: ''Title'' expand: false;
		yourself'.
	self assert: (root children first treeLabel beginsWith: '<other> ')

]
