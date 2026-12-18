extends Node

enum Area_Type {TESTAREA, CAFE, APARTMENT}

var areaDict = {
	Area_Type.TESTAREA: "res://scenes/main/Main.tscn",
	Area_Type.CAFE: "res://scenes/cafe.tscn",
	Area_Type.APARTMENT: "res://scenes/apartment.tscn"
}

var lastArea: Area_Type

func change_area(currentArea: Area_Type) :
	lastArea = currentArea
