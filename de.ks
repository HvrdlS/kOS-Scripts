set StartBurn to latlng(0,-180).
set BoosterHeight to 20.4.


setVar().
setGui().

until start{w(1).}



Set throttle to 0.
Set dist to LatLngD(StartBurn,pos).
w(1).
timeR(50).



until f{
	if(dist < LatLngD(StartBurn,pos)){p. w(0.1).}
	else{timeR(0).break.}
}



RCS on.
SAS off.
EngineV_1.
EngineV_2.
EngineV_3.
LOCK STEERING TO ship:RETROGRADE.
wp(13).
Set throttle to 0.5.

until f{if(Periapsis < 0){break.}else{p. w(0.1).}}


Set th to 540.
until f{
	if(th < LatLngD(ADDONS:TR:IMPACTPOS,LandingZone)){Set throttle to 0. break.}
	if(th >= LatLngD(ADDONS:TR:IMPACTPOS,LandingZone)){Set throttle to th + 0.2.}
	Set th to LatLngD(ADDONS:TR:IMPACTPOS,LandingZone).
	w(0.002).
}


Set throttle to 0.
Lock steering to r(up:pitch,up:yaw - 30,-90).
wp(8).
timeR(1000).


until f{p. w(0.1).SetNTT(5,22,200,90,40). if(altitude < 22500){break.}}
until f{p. w(0.1).SetNTTF(5,22,200,200,40). if(altitude < 18000){break.}}

FlapUpSet(60).
FlapDownSet(60).

SteerFl().
Engine_1().
Engine_2().

EngineV_1.
EngineV_2.
EngineV_3.


until f{
	SetDTT(10,650,((altitude / 15) * LatLngD(ADDONS:TR:IMPACTPOS,LandingZone)) + 20).
	
	printInfo(). // Print info

	if((SHIP:VERTICALSPEED * -1) / MaxSpeedV / 1.8 - ((ALT:RADAR - BoosterHeight - 250) / (SHIP:VERTICALSPEED * -1)) + 1 > 0){BREAK.}
	w(0.02).
}


SteerFl().
FlapUpSet(0).
FlapDownSet(85).
Gear on.


until f{
	printInfo(). // Print info

	if((SHIP:VERTICALSPEED * -1) / MaxSpeedV / 1.8 - ((ALT:RADAR - BoosterHeight) / (SHIP:VERTICALSPEED * -1)) + 1 > ((THR_MASS / opt) - percent * 35) / 100){
		set THROTTLE to (SHIP:VERTICALSPEED * -1) / MaxSpeedV / 1.8 - ((ALT:RADAR - BoosterHeight) / (SHIP:VERTICALSPEED * -1)) + 1.
		if(VERTICALSPEED > -12.5){LOCK STEERING TO R(up:pitch,up:yaw,SHIP:FACING:ROLL).}
		if(VERTICALSPEED < -12.5){LOCK STEERING TO R(ship:SRFRETROGRADE:pitch,ship:SRFRETROGRADE:yaw,SHIP:FACING:ROLL).}
	}
	else{SET THROTTLE TO ((THR_MASS / opt) - percent * 20) / 100.SetSTT(20,12000).}
	if ((VERTICALSPEED * -1)  <= 0.1 ){SET THROTTLE to 0.FlapUpSet(0).FlapDownSet(0).BREAK.}
	
	w(0.02).
}




















function SetNTT{
	parameter maxP,maxY,numP,numY,FlapA.
	
	if (ALT:RADAR > BoosterHeight + 1.5){
			SET pitch_n to (ADDONS:TR:IMPACTPOS:LAT*1 - LandingZone:LAT*1) * numP.
			SET yaw_n to (ADDONS:TR:IMPACTPOS:LNG*1 - LandingZone:LNG*1) * numY.

			if(yaw_n > maxY){SET yaw_n to maxY.}
			if(yaw_n < -maxY){SET yaw_n to -maxY.}
			if(pitch_n > maxP){SET pitch_n to maxP.}
			if(pitch_n < -maxP){SET pitch_n to -maxP.}
		
		
			Lock steering to  R(Ship:retrograde:pitch,Ship:retrograde:yaw,LOOKDIRUP(SHIP:UP:VECTOR,LandingZone:position):roll) + HEADING(90,0) + R(0,yaw_n,-90).
	
	
			SetFlapPos(FlapA,10,0,0).
	}else{
		SET STEERING TO up.
	}
}


function SetNTTF{
	parameter maxP,maxY,numP,numY,FlapA.
	
	if (ALT:RADAR > BoosterHeight + 1.5){
			SET pitch_n to (ADDONS:TR:IMPACTPOS:LAT*1 - LandingZone:LAT*1) * numP.
			SET yaw_n to (ADDONS:TR:IMPACTPOS:LNG*1 - LandingZone:LNG*1) * numY.

			if(yaw_n > maxY){SET yaw_n to maxY.}
			if(yaw_n < -maxY){SET yaw_n to -maxY.}
			if(pitch_n > maxP){SET pitch_n to maxP.}
			if(pitch_n < -maxP){SET pitch_n to -maxP.}
		
		
			Lock steering to  R((LandingZone:position - ADDONS:TR:IMPACTPOS:position):normalized:direction:pitch,Ship:retrograde:yaw,LOOKDIRUP(SHIP:UP:VECTOR,LandingZone:position):roll) + HEADING(90,0) + R(0,yaw_n,-90).
	
	
			SetFlapPos(FlapA,10,0,0).
	}else{
		SET STEERING TO up.
	}
}


function SetDTT{
	parameter max,num,maxS.
	
	if (ALT:RADAR > BoosterHeight + 1.5){
		if(groundspeed < maxS){
		
			SET pitch_n to (ADDONS:TR:IMPACTPOS:LAT*1 - LandingZone:LAT*1) * num.
			SET yaw_n to (ADDONS:TR:IMPACTPOS:LNG*1 - LandingZone:LNG*1) * num.

			if(yaw_n > max){SET yaw_n to max.}
			if(yaw_n < -max){SET yaw_n to -max.}
			if(pitch_n > max){SET pitch_n to max.}
			if(pitch_n < -max){SET pitch_n to -max.}

		
			Lock steering to  R(0,0,LOOKDIRUP(SHIP:UP:VECTOR,LandingZone:position):roll) + HEADING(0,90) + R(pitch_n,yaw_n,180).
	
		}else{
			LOCK STEERING TO R(ship:SRFRETROGRADE:pitch,ship:SRFRETROGRADE:yaw,SHIP:FACING:ROLL).
		}
		//SetFlapPos(60,10).
	}else{
		SET STEERING TO up.
	}
}


function SetSTT{
	parameter max,num.
	if (ALT:RADAR > BoosterHeight + 1.5){
		SAS off.

		SET pitch_n to (ADDONS:TR:IMPACTPOS:LAT*1 - LandingZone:LAT*1) * num.
		SET yaw_n to (ADDONS:TR:IMPACTPOS:LNG*1 - LandingZone:LNG*1) * num.

		if(yaw_n > max){SET yaw_n to max.}
		if(yaw_n < -max){SET yaw_n to -max.}
		if(pitch_n > max){SET pitch_n to max.}
		if(pitch_n < -max){SET pitch_n to -max.}

		LOCK STEERING to R(pitch_n,yaw_n,360 - SHIP:FACING:ROLL) + HEADING(0,90).
	}else{
		SET STEERING TO R(0,0,360 - SHIP:FACING:ROLL).
	}
}



function LatLngD{
parameter pos1,pos2.

Set ln to pos1:LNG - pos2:LNG.
Set la to pos1:LAT - pos2:LAT.

if(ln < 0){Set ln to ln * -1.}
if(la < 0){Set la to la * -1.}

return ln + la.

}

function timeR{
	parameter coif.
	set kuniverse:timewarp:mode to "RAILS".
	set kuniverse:timewarp:rate to coif.
}

function w{
	parameter time.
	wait time.
}
function wp{
	parameter time.
	Set time_out to 0.
	until f{printInfo(). w(0.1). if(time_out > time * 10){break.} Set time_out to time_out + 1. }
}

function p{
	printInfo().
}

function pos{
	return ship:geoposition.
}

function FlapUpSet{
	parameter num.
	FlapUpSetL(num).
	FlapUpSetR(num).
}

function FlapDownSet{
	parameter num.
	FlapDownSetL(num).
	FlapDownSetR(num).
}

function FlapUpSetL{parameter num. Set UpFlapAngleL to num. SHIP:PARTSNAMED("TE2.19.SS.FF.L")[0]:GETMODULE("ModuleControlSurface"):SETFIELD(EvemtNameList[5],num).}
function FlapUpSetR{parameter num. Set UpFlapAngleR to num. SHIP:PARTSNAMED("TE2.19.SS.FF.R")[0]:GETMODULE("ModuleControlSurface"):SETFIELD(EvemtNameList[5],num).}
function FlapDownSetL{parameter num. Set DownFlapAngleL to num. SHIP:PARTSNAMED("TE2.19.SS.RF.L")[0]:GETMODULE("ModuleControlSurface"):SETFIELD(EvemtNameList[5],num).}
function FlapDownSetR{parameter num. Set DownFlapAngleR to num. SHIP:PARTSNAMED("TE2.19.SS.RF.R")[0]:GETMODULE("ModuleControlSurface"):SETFIELD(EvemtNameList[5],num).}


function SetFlapPos{
	parameter num,max,yaw,yaw_max.

	Set UpFlap to ((vectorangle(ship:up:forevector, steering:vector)) - (vectorangle(ship:up:forevector, ship:facing:forevector))) * -1.
	Set DownFlap to (( vectorangle(ship:up:forevector, steering:vector)) - (vectorangle(ship:up:forevector, ship:facing:forevector))).

	if(UpFlap > max){SET UpFlap to max.}
	if(UpFlap < max* -1){SET UpFlap to max* -1.}
	if(DownFlap > max){SET DownFlap to max.}
	if(DownFlap < max* -1){SET DownFlap to max* -1.}
	
	if(yaw > yaw_max){SET yaw to yaw_max.}
	if(yaw > yaw_max* -1){SET yaw to yaw_max* -1.}
	
	FlapUpSetL(num - UpFlap - (yaw* -1)).
	FlapUpSetR(num - UpFlap - yaw).
	FlapDownSetL(num - DownFlap - (yaw* -1)).
	FlapDownSetR(num - DownFlap - yaw).

}



function Engine_1{SHIP:PARTSNAMED("TE2.19.BFS.SL.RAPTOR")[0]:GETMODULE("ModuleEnginesFX"):DOEVENT(EvemtNameListRaptorEv_1[0]).}
function Engine_2{SHIP:PARTSNAMED("TE2.19.BFS.SL.RAPTOR")[1]:GETMODULE("ModuleEnginesFX"):DOEVENT(EvemtNameListRaptorEv_2[0]).}
function Engine_3{SHIP:PARTSNAMED("TE2.19.BFS.SL.RAPTOR")[2]:GETMODULE("ModuleEnginesFX"):DOEVENT(EvemtNameListRaptorEv_3[0]).}

function EngineV_1{SHIP:PARTSNAMED("TE2.19.SS.RPTR.VAC")[0]:GETMODULE("ModuleEnginesFX"):DOEVENT(EvemtNameListRaptorVacEv_1[0]).}
function EngineV_2{SHIP:PARTSNAMED("TE2.19.SS.RPTR.VAC")[1]:GETMODULE("ModuleEnginesFX"):DOEVENT(EvemtNameListRaptorVacEv_2[0]).}
function EngineV_3{SHIP:PARTSNAMED("TE2.19.SS.RPTR.VAC")[2]:GETMODULE("ModuleEnginesFX"):DOEVENT(EvemtNameListRaptorVacEv_3[0]).}

function SteerFl{Ship:RootPart:GetModule("ModuleCommand"):DoEvent(EventNameListRootPart[0]).}


function printInfo{

	SET label_1:text to "<b>Up flaps ang: <color=#FFF100>" + CEILING(UpFlapAngleL * 100) / 100 + ", " + CEILING(UpFlapAngleR * 100) / 100 + "<color=#25D650>°</color></color></b>".
	SET label_2:text to "<b>Down flaps ang: <color=#FFF100>" + CEILING(DownFlapAngleL * 100) / 100 + ", " + CEILING(DownFlapAngleR * 100) / 100 +"<color=#25D650>°</color></color></b>".
	SET label_3:text to " ".
	SET label_4:text to "<b>Throttle percent: <color=#FFF100>" + CEILING(THROTTLE * 10000) / 100 + "<color=#25D650>%</color></color></b>".
	SET label_5:text to "<b>Height: <color=#FFF100>" + CEILING(ALT:RADAR * 100) / 100 + "<color=#25D650>m</color></color></b>".
	SET label_6:text to "<b>Apoapsis: <color=#FFF100>" + CEILING(apoapsis * 100) / 100 + "<color=#25D650>m</color></color></b>".
	SET label_7:text to "<b>Vertical speed: <color=#FFF100>" + CEILING(SHIP:VERTICALSPEED * 100) / 100 + "<color=#25D650>m</color></color></b>".
	SET label_8:text to "<b>Horizontal speed: <color=#FFF100>" + CEILING(SHIP:GROUNDSPEED * 100) / 100 + "<color=#25D650>m</color></color></b>".
	SET label_9:text to "<b>TWR speed: <color=#FFF100>" + CEILING(MaxSpeedV * 10) / 10 + "<color=#25D650>m</color></color></b>".
	SET label_10:text to "<b>TWR speed(NG): <color=#FFF100>" + CEILING(MaxSpeedH * 10) / 10 + "<color=#25D650>m</color></color></b>".

}

function landzone_set{
	parameter choice.
	if(choice = "Landing pad"){Set LandingZone to latlng(-0.205569563106463, -74.4728061532274). Set angle_lz to 320.}
	if(choice = "Launch pad"){Set LandingZone to latlng(-0.0971507424419319, -74.5577595813659). Set angle_lz to 160.}
	if(choice = "High bay"){Set LandingZone to latlng(-0.0967749596534148, -74.62173906359157). Set angle_lz to 140.}
	if(choice = "Road"){Set LandingZone to latlng(-0.0498559247315542, -74.53556535626). Set angle_lz to 120.}
	if(choice = "Bay"){Set LandingZone to latlng(-0.151697342717587, -74.6326437387409). Set angle_lz to 140.}
	if(choice = "Ship pos"){Set LandingZone to latlng(SHIP:GEOPOSITION:LAT,SHIP:GEOPOSITION:LNG). Set angle_lz to 0.}
	
	ADDONS:TR:SETTARGET(LandingZone).
}

function setVar{
	Set f to false.
	Set start to false.
	Set UpFlapAngleR to 0.
	Set UpFlapAngleL to 0.
	Set DownFlapAngleR to 0.
	Set DownFlapAngleL to 0.
	Set LandingZone to latlng(-0.0971507424419319, -74.5577595813659). // Launch pad
	ADDONS:TR:SETTARGET(LandingZone).
	
	LOCK fal to SHIP:BODY:MU/(SHIP:BODY:RADIUS+ALTITUDE)^2.
	LOCK MaxSpeedH to SHIP:AVAILABLETHRUST/SHIP:MASS.
	LOCK MaxSpeedV to SHIP:AVAILABLETHRUST/SHIP:MASS - fal.
	LOCK opt to SHIP:MAXTHRUST * 0.01.
	LOCK THR TO SHIP:MAXTHRUST * THROTTLE.
	LOCK THR_MASS to SHIP:MASS * 10.197.
	LOCK percent to (THR_MASS / opt) / 100.
	LOCK EvemtNameList to SHIP:PARTSNAMED("TE2.19.SS.FF.L")[0]:GETMODULE("ModuleControlSurface"):ALLFIELDNAMES.
	LOCK EvemtNameListRaptor to SHIP:PARTSNAMED("TE2.19.BFS.SL.RAPTOR")[0]:GETMODULE("ModuleEnginesFX"):ALLFIELDNAMES. //6 - огр. тяг.
	LOCK EvemtNameListRaptorEv_1 to SHIP:PARTSNAMED("TE2.19.BFS.SL.RAPTOR")[0]:GETMODULE("ModuleEnginesFX"):ALLEVENTNAMES.
	LOCK EvemtNameListRaptorEv_2 to SHIP:PARTSNAMED("TE2.19.BFS.SL.RAPTOR")[1]:GETMODULE("ModuleEnginesFX"):ALLEVENTNAMES.
	LOCK EvemtNameListRaptorEv_3 to SHIP:PARTSNAMED("TE2.19.BFS.SL.RAPTOR")[2]:GETMODULE("ModuleEnginesFX"):ALLEVENTNAMES.
	LOCK EvemtNameListRaptorVacEv_1 to SHIP:PARTSNAMED("TE2.19.SS.RPTR.VAC")[0]:GETMODULE("ModuleEnginesFX"):ALLEVENTNAMES.
	LOCK EvemtNameListRaptorVacEv_2 to SHIP:PARTSNAMED("TE2.19.SS.RPTR.VAC")[1]:GETMODULE("ModuleEnginesFX"):ALLEVENTNAMES.
	LOCK EvemtNameListRaptorVacEv_3 to SHIP:PARTSNAMED("TE2.19.SS.RPTR.VAC")[2]:GETMODULE("ModuleEnginesFX"):ALLEVENTNAMES.
    LOCK EventNameListRootPart to SHIP:ROOTPART:GETMODULE("ModuleCommand"):ALLEVENTNAMES.
}

function close_gui{
	gui:hide().
	UNLOCK THROTTLE.
	UNLOCK STEERING.
	Set error to stop_script. // scritp stoping
}


function start_s{
	Set start to true.
}

function setGui{
SET gui to GUI(0).

SET gui:x to 0.
SET gui:y to 31.


SET label_name to gui:ADDLABEL("<b>kOS script by <color=#FF3100>Закхуель 2.0</color></b>").
SET label_start to gui:ADDLABEL("-----------------------------").
SET label_1 to gui:ADDLABEL("").
SET label_2 to gui:ADDLABEL("").
SET label_3 to gui:ADDLABEL("").
SET label_4 to gui:ADDLABEL("").
SET label_5 to gui:ADDLABEL("").
SET label_6 to gui:ADDLABEL("").
SET label_7 to gui:ADDLABEL("").
SET label_8 to gui:ADDLABEL("").
SET label_9 to gui:ADDLABEL("").
SET label_10 to gui:ADDLABEL("").
SET label_end to gui:ADDLABEL("-----------------------------").


SET label_name:style:textcolor to YELLOW.
SET label_name:style:height to 12.
SET label_name:style:fontsize to 17.
SET label_name:style:ALIGN to "center".


set box1 to gui:ADDHLAYOUT().
set box2 to gui:ADDHLAYOUT().


SET close_button to box1:ADDBUTTON("Close").
SET start_button to box1:ADDBUTTON("Start").

SET zone_for_landing to box2:addpopupmenu().
SET zone_for_landing:options to LIST("Launch pad", "Road","Bay", "High bay","Landing pad","Ship pos").


SET zone_for_landing:onchange to landzone_set@.

SET close_button:style:HEIGHT to 20.
SET start_button:style:HEIGHT to 20.
SET zone_for_landing:style:HEIGHT to 20.

SET close_button:style:textcolor to blue.
SET start_button:style:textcolor to green.

SET close_button:onclick to close_gui@.
SET start_button:onclick to start_s@.



SET label_start:STYLE:WORDWRAP to false.
SET label_end:STYLE:WORDWRAP to false.

SET label_start:STYLE:FONTSIZE to 25.
SET label_end:STYLE:FONTSIZE to 25.

SET label_start:STYLE:TEXTCOLOR to RED.
SET label_end:STYLE:TEXTCOLOR to RED.



SET label_1:style:WORDWRAP to false.
SET label_2:style:WORDWRAP to false.
SET label_3:style:WORDWRAP to false.
SET label_4:style:WORDWRAP to false.
SET label_5:style:WORDWRAP to false.
SET label_6:style:WORDWRAP to false.
SET label_7:style:WORDWRAP to false.
SET label_8:style:WORDWRAP to false.
SET label_9:style:WORDWRAP to false.
SET label_10:style:WORDWRAP to false.


SET label_1:style:FONTSIZE to 17.
SET label_2:style:FONTSIZE to 17.
SET label_3:style:FONTSIZE to 17.
SET label_4:style:FONTSIZE to 17.
SET label_5:style:FONTSIZE to 17.
SET label_6:style:FONTSIZE to 17.
SET label_7:style:FONTSIZE to 17.
SET label_8:style:FONTSIZE to 17.
SET label_9:style:FONTSIZE to 17.
SET label_10:style:FONTSIZE to 17.



SET label_1:style:HEIGHT to 12.
SET label_2:style:HEIGHT to 12.
SET label_3:style:HEIGHT to 12.
SET label_4:style:HEIGHT to 12.
SET label_5:style:HEIGHT to 12.
SET label_6:style:HEIGHT to 12.
SET label_7:style:HEIGHT to 12.
SET label_8:style:HEIGHT to 12.
SET label_9:style:HEIGHT to 12.
SET label_10:style:HEIGHT to 12.




SET label_1:style:TEXTCOLOR to rgb(1,0,0.3).
SET label_2:style:TEXTCOLOR to rgb(1,0,0.3).
SET label_3:style:TEXTCOLOR to white.
SET label_4:style:TEXTCOLOR to rgb(0.169, 0.892, 0.917).
SET label_5:style:TEXTCOLOR to rgb(0.169, 0.892, 0.917).
SET label_6:style:TEXTCOLOR to rgb(0.169, 0.892, 0.917).
SET label_7:style:TEXTCOLOR to rgb(0.169, 0.892, 0.917).
SET label_8:style:TEXTCOLOR to rgb(0.169, 0.892, 0.917).
SET label_9:style:TEXTCOLOR to rgb(0.169, 0.892, 0.917).
SET label_10:style:TEXTCOLOR to rgb(0.169, 0.892, 0.917).


gui:show().
}