class_name TestCase
extends Node
## Base class for unit tests. Put tests in res://tests/test_*.gd, extend TestCase,
## and name each test method test_*. Methods may use await.

var failures: Array[String] = []


func before_each() -> void:
	pass


func after_each() -> void:
	pass


func fail(msg: String) -> void:
	failures.append(msg)


func assert_true(cond: bool, msg := "expected true") -> void:
	if not cond:
		fail(msg)


func assert_false(cond: bool, msg := "expected false") -> void:
	if cond:
		fail(msg)


func assert_eq(got, want, msg := "") -> void:
	if typeof(got) != typeof(want) and not (_num(got) and _num(want)):
		fail("%s got %s (%s), want %s (%s)" % [msg, got, type_string(typeof(got)), want, type_string(typeof(want))])
	elif got != want:
		fail("%s got %s, want %s" % [msg, got, want])


func assert_ne(got, other, msg := "") -> void:
	if got == other:
		fail("%s got %s, expected something else" % [msg, got])


func assert_almost(got: float, want: float, eps := 0.001, msg := "") -> void:
	if absf(got - want) > eps:
		fail("%s got %f, want %f (eps %f)" % [msg, got, want, eps])


func assert_not_null(v, msg := "expected a value, got null") -> void:
	if v == null:
		fail(msg)


func _num(v) -> bool:
	return typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT
