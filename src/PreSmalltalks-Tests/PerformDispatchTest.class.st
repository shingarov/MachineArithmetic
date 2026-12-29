Class {
	#name : #PerformDispatchTest,
	#superclass : #TestCase,
	#category : #'PreSmalltalks-Tests'
}

{ #category : #utilities }
PerformDispatchTest >> isDivisible [
	^ #Yes
]

{ #category : #utilities }
PerformDispatchTest >> isDivisibleBy: aNumber [
	^ 'Not a chance'
]

{ #category : #utilities }
PerformDispatchTest >> perform: selector [
	<primitive: 83>
	^ #somethingElse
]

{ #category : #tests }
PerformDispatchTest >> test1 [
	| got exp |
	got := { self . self . self } collect: #isDivisibleBy:.
	exp := #( somethingElse somethingElse somethingElse).
	self assert: got = exp.


	
	
	
	
]
