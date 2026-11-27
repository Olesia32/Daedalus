Class {
	#name : 'DdDesignerThemeTest',
	#superclass : 'DdTestCase',
	#category : 'Daedalus-Tests-UI',
	#package : 'Daedalus-Tests',
	#tag : 'UI'
}

{ #category : 'tests' }
DdDesignerThemeTest >> testSoftColorsAreTranslucent [
	"Filled areas must not hide what is under them; lines and text are solid."
	self assert: DdDesignerTheme accentSoft alpha < 1.
	self assert: DdDesignerTheme selectionSoft alpha < 1.
	self assert: DdDesignerTheme dropSoft alpha < 1.
	self assert: DdDesignerTheme outline alpha < 1.
	self assert: DdDesignerTheme selection alpha equals: 1.
	self assert: DdDesignerTheme ink alpha equals: 1

]

{ #category : 'tests' }
DdDesignerThemeTest >> testSoftColorsKeepTheirHue [
	self assert: DdDesignerTheme selectionSoft red equals: DdDesignerTheme selection red.
	self assert: DdDesignerTheme accentSoft green equals: DdDesignerTheme accent green.
	self assert: DdDesignerTheme dropSoft blue equals: DdDesignerTheme drop blue

]
