"
I represent a widget in the layout model: a presenter held in an instance variable of the edited class and added to a
layout by that variable, e.g. `add: submitButton`. I am always a leaf.

### Hierarchy
`Object`
`DdLayoutNode`
`DdWidgetNode` (this is me)

### Public API
- `DdWidgetNode>>#varName` — the name of the instance variable
"
Class {
	#name : 'DdWidgetNode',
	#superclass : 'DdLayoutNode',
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'accessing' }
DdWidgetNode >> displayLabel [

	^ self varName
]

{ #category : 'testing' }
DdWidgetNode >> isWidgetNode [
	^ true
]

{ #category : 'printing' }
DdWidgetNode >> printOn: aStream [
	aStream
		nextPutAll: self varName;
		space;
		print: self addSelector;
		space;
		print: self constraintArguments
]

{ #category : 'labels' }
DdWidgetNode >> treeLabel [
	| constraints |
	constraints := self constraintsLabel.
	^ constraints isEmpty
		  ifTrue: [ self varName ]
		  ifFalse: [ self varName , ' [' , constraints , ']' ]
]

{ #category : 'accessing' }
DdWidgetNode >> varName [
	^ addMessage arguments first name
]

{ #category : 'accessing' }
DdWidgetNode >> widgetNames [
	^ { self varName }
]
