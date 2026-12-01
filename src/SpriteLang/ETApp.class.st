"
Type application: e [t]
"
Class {
	#name : #ETApp,
	#superclass : #'ΛExpression',
	#instVars : [
		'expr',
		'rtype'
	],
	#category : #SpriteLang
}

{ #category : #'instance creation' }
ETApp class >> expr: e rtype: t [
	^self basicNew
		expr: e;
		rtype: t;
		yourself
]

{ #category : #Visitable }
ETApp >> accept: aVisitor [
	^self copy
		expr:  (expr  accept: aVisitor);
		rtype: (rtype accept: aVisitor);
		yourself
]

{ #category : #reflect }
ETApp >> bkAppT: tArgs [
	^expr bkAppT: {rtype},tArgs
]

{ #category : #'reflect - embedding' }
ETApp >> embed [
"
go (ETApp e t _)    = go e -- F.ETApp (go e) (rTypeSort t)
"
	^expr embed
]

{ #category : #accessing }
ETApp >> expr [
	^ expr
]

{ #category : #accessing }
ETApp >> expr: anObject [
	expr := anObject
]

{ #category : #'as yet unclassified' }
ETApp >> goSubsTyExpr: su [ 
	^ETApp expr: (expr goSubsTyExpr: su) rtype: (rtype subsTy: su)
]

{ #category : #accessing }
ETApp >> rtype [
	^ rtype
]

{ #category : #accessing }
ETApp >> rtype: anObject [
	rtype := anObject
]

{ #category : #printing }
ETApp >> spriteOn: aStream indent: level [ 
	aStream nextPutAll: 'ETApp('.
	expr spriteOn: aStream indent: level.
	aStream nextPutAll: ' @ '.
	rtype spriteOn: aStream indent: level.
	aStream nextPutAll: ')'.
]

{ #category : #'as yet unclassified' }
ETApp >> synth: Γ [
"
     Γ ⊦ e ==> all a. s
     ----------------------- [Syn-TApp]
     Γ ⊦ e[t] ==> s [a := t]
"
	| ce_te ce te tt |
	ce_te := expr synth: Γ.
	ce := ce_te first.  te := ce_te last.
	(te isKindOf: TAll) ifFalse: [ self error: 'Type Application to non-forall' ].
	tt := Γ refresh: rtype.
	^{ ce . te type tsubst: tt tVar: te var }
]

{ #category : #'α-renaming' }
ETApp >> uniq2: α [
	^self class
		expr: (expr uniq2: α)
		rtype: (rtype uniq2: α)

]
