"
I hold the colors of the designer's own overlays (selection frame, drop indicator, container outlines, labels) on my
class side, so they are defined in one place.

### Hierarchy
`Object`
`DdDesignerTheme` (this is me)
"
Class {
	#name : 'DdDesignerTheme',
	#superclass : 'Object',
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'colors' }
DdDesignerTheme class >> accent [

	^ Color r: 0.45 g: 0.33 b: 0.78
]

{ #category : 'colors' }
DdDesignerTheme class >> accentSoft [

	^ self accent alpha: 0.18
]

{ #category : 'colors' }
DdDesignerTheme class >> drop [

	^ Color r: 0.12 g: 0.62 b: 0.54
]

{ #category : 'colors' }
DdDesignerTheme class >> dropSoft [

	^ self drop alpha: 0.2
]

{ #category : 'colors' }
DdDesignerTheme class >> ink [

	^ Color r: 0.17 g: 0.19 b: 0.23
]

{ #category : 'colors' }
DdDesignerTheme class >> onAccent [

	^ Color white
]

{ #category : 'colors' }
DdDesignerTheme class >> outline [

	^ (Color r: 0.35 g: 0.38 b: 0.45) alpha: 0.4
]

{ #category : 'colors' }
DdDesignerTheme class >> selection [

	^ Color r: 0.33 g: 0.45 b: 0.86
]

{ #category : 'colors' }
DdDesignerTheme class >> selectionSoft [

	^ self selection alpha: 0.18
]
