"
I keep the undo and redo history of the designer. A snapshot is the source of the methods the designer changes
(`defaultLayout` and `initializePresenters`); a checkpoint is taken before each change, and undo or redo compiles a
snapshot back into the class.

### Hierarchy
`Object`
`DdLayoutHistory` (this is me)

### Instance Variables
- _targetClass_: `Class` — the class being designed
- _undoStack_: `OrderedCollection` — the snapshots to go back to
- _redoStack_: `OrderedCollection` — the snapshots undone
- _lastSnapshot_: `Dictionary` — the state after the last change

### Public API
- `DdLayoutHistory class>>#forClass:` — a history of a class
- `DdLayoutHistory>>#checkpoint` — records the state before a change
- `DdLayoutHistory>>#undo` / `#redo`
"
Class {
	#name : 'DdLayoutHistory',
	#superclass : 'Object',
	#instVars : [
		'targetClass',
		'undoStack',
		'redoStack',
		'lastSnapshot'
	],
	#category : 'Daedalus-Daedalus-LayoutModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-LayoutModel'
}

{ #category : 'instance creation' }
DdLayoutHistory class >> forClass: arg1 [

	^ self new setClass: arg1
]

{ #category : 'constants' }
DdLayoutHistory class >> maxDepth [

	^ 50
]

{ #category : 'constants' }
DdLayoutHistory class >> trackedSelectors [

	^ #( #defaultLayout #initializePresenters )
]

{ #category : 'testing' }
DdLayoutHistory >> canRedo [

	^ redoStack notEmpty
]

{ #category : 'testing' }
DdLayoutHistory >> canUndo [

	^ undoStack notEmpty
]

{ #category : 'recording' }
DdLayoutHistory >> checkpoint [

	| tmp1 |
	tmp1 := self currentSnapshot.
	tmp1 = lastSnapshot ifTrue: [ ^ false ].
	nil.
	undoStack addLast: lastSnapshot.
	undoStack size > self class maxDepth ifTrue: [ undoStack removeFirst ].
	redoStack removeAll.
	lastSnapshot := tmp1.
	^ true
]

{ #category : 'private' }
DdLayoutHistory >> currentSnapshot [
	"The tracked methods and the instance variables of the class."

	| snapshot |
	snapshot := Dictionary new.
	self class trackedSelectors do: [ :each |
		snapshot at: each put: ((targetClass includesSelector: each) ifTrue: [ (targetClass >> each) sourceCode ]) ].
	snapshot at: #'_instVars' put: (targetClass instVarNames collect: [ :each | each asString ]) asArray.
	^ snapshot

]

{ #category : 'private' }
DdLayoutHistory >> isReferenced: aName [
	"Cautious: any method of the class or its subclasses whose source mentions aName keeps it."

	^ targetClass withAllSubclasses anySatisfy: [ :each |
		  each methods anySatisfy: [ :method | method sourceCode includesSubstring: aName ] ]

]

{ #category : 'actions' }
DdLayoutHistory >> redo [

	self checkpoint.
	self canRedo ifFalse: [ ^ false ].
	undoStack addLast: lastSnapshot.
	self restore: redoStack removeLast.
	^ true
]

{ #category : 'accessing' }
DdLayoutHistory >> redoSize [

	^ redoStack size
]

{ #category : 'private' }
DdLayoutHistory >> removeInstVarsNotIn: wanted [

	(targetClass instVarNames collect: [ :each | each asString ]) do: [ :each |
		((wanted includes: each) or: [ self isReferenced: each ]) ifFalse: [
			targetClass removeInstVarNamed: each ] ]

]

{ #category : 'private' }
DdLayoutHistory >> restore: aSnapshot [
	"Instance variables first (a rename is undone by renaming back), then the methods, then variables
	the restored state does not have and nothing refers to any more."

	| wanted |
	wanted := aSnapshot at: #'_instVars' ifAbsent: [ nil ].
	wanted ifNotNil: [ self restoreInstVars: wanted ].
	aSnapshot keysAndValuesDo: [ :selector :source |
		selector = #'_instVars' ifFalse: [
			source
				ifNil: [ (targetClass includesSelector: selector) ifTrue: [ targetClass removeSelector: selector ] ]
				ifNotNil: [
					((targetClass includesSelector: selector) and: [ (targetClass >> selector) sourceCode = source ])
						ifFalse: [ targetClass compile: source ] ] ] ].
	wanted ifNotNil: [ self removeInstVarsNotIn: wanted ].
	lastSnapshot := self currentSnapshot

]

{ #category : 'private' }
DdLayoutHistory >> restoreInstVars: wanted [

	| current missing extra |
	current := targetClass instVarNames collect: [ :each | each asString ].
	missing := wanted reject: [ :each | current includes: each ].
	extra := current reject: [ :each | wanted includes: each ].
	(missing size = 1 and: [ extra size = 1 ]) ifTrue: [
		^ [ (RBRenameInstanceVariableRefactoring rename: extra first to: missing first in: targetClass) execute ]
			  on: Error
			  do: [ targetClass addInstVarNamed: missing first ] ].
	missing do: [ :each | targetClass addInstVarNamed: each ]

]

{ #category : 'initialization' }
DdLayoutHistory >> setClass: arg1 [

	targetClass := arg1.
	undoStack := OrderedCollection new.
	redoStack := OrderedCollection new.
	lastSnapshot := self currentSnapshot
]

{ #category : 'accessing' }
DdLayoutHistory >> targetClass [

	^ targetClass
]

{ #category : 'actions' }
DdLayoutHistory >> undo [

	self checkpoint.
	self canUndo ifFalse: [ ^ false ].
	redoStack addLast: lastSnapshot.
	self restore: undoStack removeLast.
	^ true
]

{ #category : 'accessing' }
DdLayoutHistory >> undoSize [

	^ undoStack size
]
