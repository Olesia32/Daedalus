"
Please describe the package using the class comment of the included manifest class. The manifest class also includes other additional metadata for the package. These meta data are used by other tools such as the SmalllintManifestChecker and the critics Browser
"
Class {
	#name : 'ManifestDaedalus',
	#superclass : 'PackageManifest',
	#category : 'Daedalus-Manifest',
	#package : 'Daedalus',
	#tag : 'Manifest'
}

{ #category : 'code-critics' }
ManifestDaedalus class >> ruleBadMessageRule2V1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'DdPropertyDescriptor class' #forPresenter: #true)) #'2026-05-17T12:13:21.811+03:00') #(#(#RGMethodDefinition #(#DdCanvasPresenter #ddOnMouseDown: #false)) #'2026-05-17T18:50:35.496+03:00') #(#(#RGPackageDefinition #(#Daedalus)) #'2026-05-18T01:43:02.335+03:00') )
]

{ #category : 'code-critics' }
ManifestDaedalus class >> ruleCollectionProtocolRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#DdKeywordProperties #patchSource: #false)) #'2026-11-23T14:31:14.788+02:00') )
]

{ #category : 'code-critics' }
ManifestDaedalus class >> ruleEmptyExceptionHandlerRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#DdLabelPropertyDescriptor #addSpecificFieldsTo:for: #false)) #'2026-05-17T12:49:04.284+03:00') #(#(#RGMethodDefinition #(#DdCheckboxGroupPropertyDescriptor #rebuildSelectionCheckboxes #false)) #'2026-05-17T14:32:56.327+03:00') )
]

{ #category : 'code-critics' }
ManifestDaedalus class >> ruleEqualsTrueRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#DdUnaryProperties #patchSource: #false)) #'2026-12-03T13:01:51.3+02:00') )
]

{ #category : 'code-critics' }
ManifestDaedalus class >> ruleStringConcatenationRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#DdCanvasMap #mapNode:to:at: #false)) #'2026-11-24T15:58:05.949+02:00') )
]

{ #category : 'code-critics' }
ManifestDaedalus class >> ruleTempsReadBeforeWrittenRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#DdCanvasPresenter #heldPresenterAt: #false)) #'2026-11-24T14:34:27.347+02:00') )
]

{ #category : 'code-critics' }
ManifestDaedalus class >> ruleUnclassifiedMethodsRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#DdCanvasPresenter #heldPresenterAt: #false)) #'2026-11-24T14:34:30.658+02:00') )
]
