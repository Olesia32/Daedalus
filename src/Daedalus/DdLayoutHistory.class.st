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

	| tmp1 |
	tmp1 := Dictionary new.
	self class trackedSelectors do: [ :arg1 |
			tmp1 at: arg1 put: ((targetClass includesSelector: arg1) ifTrue: [
					 (targetClass >> arg1) sourceCode ]) ].
	^ tmp1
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
DdLayoutHistory >> restore: arg1 [

	arg1 keysAndValuesDo: [ :arg2 :arg3 |
			arg3
				ifNil: [
						(targetClass includesSelector: arg2) ifTrue: [
							targetClass removeSelector: arg2 ] ]
				ifNotNil: [
						((targetClass includesSelector: arg2) and: [
							 (targetClass >> arg2) sourceCode = arg3 ]) ifFalse: [
							targetClass compile: arg3 ] ] ].
	lastSnapshot := self currentSnapshot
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
