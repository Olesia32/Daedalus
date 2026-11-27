"
Stands in for the canvas in front of a DdInputShieldMorph: answers a fixed preview container morph.
"
Class {
	#name : 'DdPreviewContainerStub',
	#superclass : 'Object',
	#instVars : [
		'container'
	],
	#category : 'Daedalus-Tests-Support',
	#package : 'Daedalus-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
DdPreviewContainerStub >> container: aMorphOrNil [
	container := aMorphOrNil

]

{ #category : 'accessing' }
DdPreviewContainerStub >> previewContainerMorph [
	^ container

]
