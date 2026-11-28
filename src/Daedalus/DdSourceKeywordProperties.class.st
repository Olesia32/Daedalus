"
I am a keyword property whose argument is written as a given piece of code (e.g. a Date as (Date year: 2026 month: 11 day: 28)) while the live preview gets the object itself.
"
Class {
	#name : 'DdSourceKeywordProperties',
	#superclass : 'DdKeywordProperties',
	#instVars : [
		'source'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'accessing' }
DdSourceKeywordProperties >> source: aString [
	source := aString

]

{ #category : 'translating' }
DdSourceKeywordProperties >> valueSource [
	^ source

]
