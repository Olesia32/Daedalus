"
I remove the statements 'varName selector ...' from initializePresenters (a cleared style field, an emptied items list) and undo the property on the live preview.
"
Class {
	#name : 'DdRemoveProperties',
	#superclass : 'DdPresenterProperties',
	#instVars : [
		'selector',
		'styleKey',
		'liveBlock'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'operations' }
DdRemoveProperties >> applyTo: aPresenter [
	"Back to the default on the live preview: a style property is dropped, anything else is up to liveBlock."

	(styleKey notNil and: [ aPresenter respondsTo: #removeStyleProperty: ]) ifTrue: [
		aPresenter removeStyleProperty: styleKey ].
	liveBlock ifNotNil: [ [ liveBlock value: aPresenter ] on: Error do: [ ] ]

]

{ #category : 'accessing' }
DdRemoveProperties >> liveBlock: aOneArgBlock [
	liveBlock := aOneArgBlock

]

{ #category : 'translating' }
DdRemoveProperties >> patchSource: anAst [
	"Removes the statements 'varName selector ...' (the form the designer writes)."

	| toRemove |
	toRemove := anAst body statements select: [ :stmt |
		stmt isMessage and: [
			stmt receiver isVariable and: [
				stmt receiver name = varName and: [ stmt selector = selector asSymbol ] ] ] ].
	toRemove do: [ :each | anAst body removeNode: each ].
	^ anAst

]

{ #category : 'accessing' }
DdRemoveProperties >> selector: aString [
	selector := aString

]

{ #category : 'accessing' }
DdRemoveProperties >> styleKey: aSymbol [
	styleKey := aSymbol

]
