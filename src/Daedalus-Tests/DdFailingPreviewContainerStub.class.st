"
A canvas whose preview container cannot be read: the shield must survive it.
"
Class {
	#name : 'DdFailingPreviewContainerStub',
	#superclass : 'Object',
	#category : 'Daedalus-Tests-Support',
	#package : 'Daedalus-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
DdFailingPreviewContainerStub >> previewContainerMorph [
	^ self error: 'boom'

]
