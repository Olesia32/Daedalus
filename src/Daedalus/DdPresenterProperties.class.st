"
I am the abstract base for all objects that describe a single property change to a presenter. I know which instance variable I
target via varName, but I leave it to subclasses to define how to apply the change to a live presenter and how to patch its source AST.

### Hierarchy
`Object`
`DdPresenterProperties` (this is me)

### Instance Variables
- _varName_: `String` — the instance variable name in the edited presenter that this property targets
"
Class {
	#name : 'DdPresenterProperties',
	#superclass : 'Object',
	#instVars : [
		'varName'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'translating' }
DdPresenterProperties >> belongsToVar: aStatement [
	"aStatement is the assignment of varName or a message (cascade) sent to it."

	| receiver |
	aStatement isAssignment ifTrue: [ ^ aStatement variable name = varName ].
	(aStatement isMessage or: [ aStatement isCascade ]) ifFalse: [ ^ false ].
	receiver := aStatement receiver.
	[ receiver isMessage ] whileTrue: [ receiver := receiver receiver ].
	^ receiver isVariable and: [ receiver name = varName ]

]

{ #category : 'translating' }
DdPresenterProperties >> insertStatement: aNode into: anAst [
	"Puts aNode after the last statement about varName that follows its assignment, so the lines of a
	widget keep the order in which they were added. Answers false (nothing inserted) when the variable
	is not assigned in anAst."

	| statements start last |
	statements := anAst body statements.
	start := statements findFirst: [ :each | each isAssignment and: [ each variable name = varName ] ].
	start = 0 ifTrue: [ ^ false ].
	last := statements at: start.
	start + 1 to: statements size do: [ :index |
		(self belongsToVar: (statements at: index)) ifTrue: [ last := statements at: index ] ].
	anAst body addNode: aNode after: last.
	^ true

]

{ #category : 'translating' }
DdPresenterProperties >> patchSource: anAst [ 
    "Abstract. Subclasses insert or replace the relevant statement in anAst's body and return the patched AST."

    ^ self subclassResponsibility
]

{ #category : 'accessing' }
DdPresenterProperties >> varName [ 
^ varName 
]

{ #category : 'accessing' }
DdPresenterProperties >> varName: aString [ 
varName := aString 
]
