clearscreen.
if ADDONS:TR:AVAILABLE {
   if ADDONS:TR:HASIMPACT {
     PRINT ADDONS:TR:IMPACTPOS.
    } 
}

SET runMode to 0.
when throttle = 0 then { 
 set STEERINGMANAGER:MAXSTOPPINGTIME to 15.
 set STEERINGMANAGER:PITCHPID:KD to 2.
 set STEERINGMANAGER:YAWPID:KD to 2.
 preserve.	
} 

when throttle > 0 then {
 set STEERINGMANAGER:MAXSTOPPINGTIME to 15.
 set STEERINGMANAGER:PITCHPID:KD to 1.
 set STEERINGMANAGER:YAWPID:KD to 1.
 preserve.
}

RCS on.
SAS off.
SET landingpad TO vessel("My Mum Wonders About Me"):geoposition. //change to your landing pad latitude and longtitude
SET targetDistOld TO 0.
SET landingpoint TO ADDONS:TR:IMPACTPOS.
set lngoff to (ADDONS:TR:IMPACTPOS:LNG - landingpad:LNG)*10472.
set latoff to (ADDONS:TR:IMPACTPOS:LAT - landingpad:LAT)*10472.
RCS on.
lock steering to heading (-(landingpad:heading-180), 40).     //all this is used to get around the problem of kOS' slow and inefficient steering problem
wait 0.5.
lock steering to heading (-(landingpad:heading-180), 50).
wait 0.5.
lock steering to heading (-(landingpad:heading-180), 60).
wait 0.5.
lock steering to heading (-(landingpad:heading-180), 70).
wait 0.5.
lock steering to heading (-(landingpad:heading-180), 80).
wait 0.5.
lock steering to lookDirUp( up:forevector, ship:facing:topvector).
lock steering to heading (landingpad:heading, 100).
wait 0.5.
lock steering to heading (landingpad:heading, 110).
wait 0.5.
lock steering to heading (landingpad:heading, 120).
wait 0.5.
lock steering to heading (landingpad:heading, 130).
wait 0.5.
lock steering to heading (landingpad:heading, 140).
wait 0.5.
lock steering to heading (landingpad:heading, 150).
wait 0.5.
lock steering to heading (landingpad:heading, 160).
wait 0.5.
lock steering to heading (landingpad:heading, 170).
wait 0.5.
lock steering to heading (landingpad:heading, 180).
wait 0.5.
toggle AG7.
toggle AG6.//switches from all engines to three engine mode. delete this if you have a different acion group assigned/using a different vessel.
lock throttle to 1.
RCS off.
when altitude > 4000 then {
	set lngoff to (landingpad:LNG - ADDONS:TR:IMPACTPOS:LNG)*10472.
	set latoff to (landingpad:LAT - ADDONS:TR:IMPACTPOS:LAT)*10472.
	wait 0.1.
	preserve.
}

when lngoff > 1000 then {	
	lock throttle to 0.4.
}
				
when lngoff > 100 then {  //how far past the landing pad your impact position should be so that after the entry burn the impact position will be roughly near the landing pad. Experiment with this until you get what you desire.
	SET throttle TO 0.
	unlock throttle.
    unlock steering.
    wait until ship:verticalspeed < -300.
    run Landing. //landing guidance start
}
                                                          //fine tuning values for latitude
When throttle > 0 then {
when latoff < -20 then {
lock steering to heading (landingpad:Heading - 2,0).
preserve.
}

when latoff > 20 then {
lock steering to heading (landingpad:heading + 2,0).
preserve.
}

}

toggle ag6.
wait until ship:verticalspeed < -5.
print "Boostback burn succesful". //I reccommend turning on Mechjeb's SVEL- for this coast phase
unlock steering.
wait until ship:verticalspeed < 300.
run Landing.  