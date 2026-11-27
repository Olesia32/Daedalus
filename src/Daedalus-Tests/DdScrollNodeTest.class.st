Class {
	#name : 'DdScrollNodeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-LayoutModel',
	#package : 'Daedalus-Tests',
	#tag : 'LayoutModel'
}

{ #category : 'tests' }
DdScrollNodeTest >> testConstraintPropertiesFor [
	"Child has no handles nor constraints."
	| scroll |
	scroll := self parse: 'SpScrollableLayout new child: a; yourself'.
	self assert: scroll children first resizeHandles equals: #(  ).
	self assert: (scroll constraintPropertiesFor: scroll children first) isEmpty

]
