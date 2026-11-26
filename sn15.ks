clearscreen.
on ag10 {
    aborttest().
}

prep().
fuel().
hop().
detanking().
lock steering to lookdirup(angleaxis(pitchang,vcrs(velocity:surface,body:position-ship:position))*velocity:surface, facing:topvector).


function prep {
    on ag10 {
       aborttest().
    }  

    print "Welcome to Starship Test Software V4!".
    print "Running hardware, preparings for software...".
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    set goal to "5KM Hop".
    lock throttle to 0.
    set h to alt:radar.
    lock altit to alt:radar-h.
    lock myvel to ship:velocity:surface:mag.
    set shiptop to ship:facing:topvector.
    set targetalt to 5000.
    set landingZone to latlng(-5.466,-84.0333).
    set errorScaling to 1.
    lock steering to heading(90,90).
    set hts to ship:partsnamed("externalTankRound").
    set r1 to hts[0].
    set r2 to hts[1].
    set r3 to r1:resources.
    set r4 to r2:resources.
    set r5 to r3[0].
    set r6 to r3[1].
    set r7 to r4[0].
    set r8 to r4[1].
    set r5:enabled to true.
    set r6:enabled to true.
    set r7:enabled to true.
    set r8:enabled to true.
    set partlist to ship:partsnamed("hinge.01").
    set eng1 to ship:partstagged("Vector1")[0].
    set eng2 to ship:partstagged("Vector2")[0].
    set eng3 to ship:partstagged("Vector3")[0].
    set upvec to ship:up:vector.
    partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    eng1:activate.
    eng2:activate.
    eng3:activate.
    lock g to constant:g * body:mass / body:radius^2.
    set thr to 1106.
    clearVecDraws().
    print "Goal: " + goal.
    print "Press 9".
    wait 1.
    wait until ag9.
    set now to time:seconds.
    lock testtime to time:seconds - now.
    wait 0.1.
    toggle ag9.
    set teststatus to "Fueling".
    print "Go for test".
}

function fuel {
    on ag10 {
       aborttest().
    }  

    print "Beginning fueling".
    print "Awaiting for fueling end, press 9 to end".
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    toggle ag1.
    toggle ag2.
    toggle ag3.
    toggle ag9.
    print "Fueling finished, press 9".
    wait 1.
    until ag9 {
        printing().
    }

    set teststatus to goal + " go".
    toggle ag1.
    toggle ag2.
    toggle ag3.
    set r5:enabled to false.
    set r6:enabled to false.
    set r7:enabled to false.
    set r8:enabled to false.
    wait 4.
}

function hop {
    on ag10 {
       aborttest().
    }  

    set l to 1.
    lock curthr to eng1:thrust + eng2:thrust + eng3:thrust.
    set east to vcrs(ship:up:vector, ship:north:vector).
    toggle ag3.
    wait 2.
    rcs off.
    sas off.
    lock throttle to 0.05.
    toggle ag3.
    eng1:activate.
    eng2:activate.
    eng3:activate.
    lock maxDecel to (thr / ship:mass) - g.	
    lock impactTime to altit / abs(ship:verticalspeed).
    set maxthr to ship:maxthrust.
    set g to body:mu/(body:radius)^2.
    set thr to 1659.
    set twr to thr/(ship:mass*g).
    wait 1.
    set n to time:seconds.
    lock t to time:seconds - n.
    set desiredtwr to 1.14.
    set thrvalue to desiredtwr*ship:mass*g/thr.
    lock throttle to min(thrvalue, t/3.5).
    print twr.
    print "Test began".
    lock steering to up + r(0,0,270).
    wait until altit>10.
    lock latoff to (landingZone:lat-addons:tr:impactpos:lat)*10472.
    lock lngoff to (landingZone:lng-addons:tr:impactpos:lng)*10472.
    set desiredtwr to 1.13.
    lock throttle to thrvalue.
    until altit > 130 { 
        hopprinting().
    }

    set desiredtwr to 1.11.
    until altit > 280 { 
        hopprinting().
    }

    set desiredtwr to 1.09.
    until altit > 475 { 
        hopprinting().
    }

    lock steering to up + r(0,0,235).
    set desiredtwr to 1.07.
    until altit > 675 { 
        hopprinting().
    }

    set desiredtwr to 1.03.
    until altit > 2860 { 
        hopprinting().
    }

    lock vec1 to (eng1:position+eng3:position)/2.
    lock vec2 to v(0,0,0)-vec1.
    lock vec3 to rotatefromto(vec2,ship:facing:forevector).
    lock vec4 to vec3*up:vector.
    lock dir to lookdirup(vec4,-east).
    lock steering to dir.
    wait 0.5.
    eng2:shutdown. 
    set thr to 1659*0.33.
    set twr to thr/(ship:mass*g).
    set desiredtwr to 0.99.
    wait 1.5.
    set desiredtwr to 1.05.
    until altit > 4830 { 
        hopprinting().
    }

    lock vec1 to (eng1:position+eng2:position)/2.
    wait 0.5.
    eng3:shutdown.
    set thr to 1659*0.66.
    set twr to eng1:thrust/(ship:mass*g).
    set desiredtwr to 0.75.
    until ship:verticalspeed < 26 { 
        hopprinting().
    }

    set desiredtwr to 0.8.
    until altit > targetalt { 
        hopprinting().
    }
 
    print "SN15 is in target altitude".
    wait 1.
    set desiredtwr to 0.85.
    until ship:verticalspeed < 5 { 
        hopprinting().
    }

    toggle ag6.   
    set desiredtwr to 1.
    wait 7.
    set steeringManager:maxstoppingtime to 15.
    rcs on.
    set l to 2.
    set n to time:seconds.
    lock t to time:seconds - n.
    set desiredtwr to 0.92.
    lock throttle to max(0, thrvalue-t/2).
    lock steering to up + r(0,-90,270).
    partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    wait 0.1.
    partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -50).
    partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -50).
    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", 15).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", 15).
    wait 3.
    toggle ag6.
    eng1:shutdown.
    set steeringManager:maxstoppingtime to 0.3.
    partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -35).
    partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -35).
    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -35).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -35).
    wait 4.
    partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    lock steering to up + r(0,steerpitch1,270+steerroll1).
    set stopDist to 250.
    until altit < stopDist+220 {
        hopprinting().
    }

    set r5:enabled to true.
    set r6:enabled to true.
    set r7:enabled to true.
    set r8:enabled to true.
    set l to 4.
    partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    wait 0.1.
    partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -90).
    partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -90).
    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", 15).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", 15).
    eng3:activate.
    lock throttle to min(0.4, t/0.9).
    lock steering to lookdirup(-ship:velocity:surface,ship:facing:topvector).
    wait 0.3.
    eng1:activate.
    lock aoa to -2.
    until vang(ship:facing:vector, upvec)<10 {
        hopprinting().
    }

    partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -90).
    partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -90).
    lock steering to getSteering().
    set l to 4.
    lock throttle to idealThrottle.
    until ship:verticalspeed > -14 {
        hopprinting().
    }

    gear on.
    lock steering to lookdirup(-ship:velocity:surface,ship:facing:topvector).
    until ship:verticalspeed > -4 {
        hopprinting().
    }
    
    lock steering to lookdirup(upvec,ship:facing:topvector).
    until ship:verticalspeed > -2 or altit < 4 {
        hopprinting().
    }

    set latoff to latoff.
    set lngoff to lngoff.
    until ship:status = "Landed" {
        hopprinting().
    }

    lock throttle to 0.05.
    print "Test completed, SN15 has landed".
    wait 2.
    lock throttle to 0.
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    set teststatus to "Completed".
    detanking().
}

function hopprinting {
    clearscreen.
    if l = 2 {
        set thr to 1106.
    } else if l = 1 {
        set thr to ship:availablethrust.
    } else if l = 4 {
        set thr to 1106.
        print "Landing Burn Alt: " + stopDist + "M".
        set stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
        set idealThrottle to stopDist / altit.		
    }

    set thrvalue to desiredtwr*ship:mass*g/thr.
    set twr to thr / (ship:mass*g).
    print "Test lenght: " + t + " Seconds".
    print "Current throttle: " + curthr + "kn".
    print "Maximum throttle: " + maxthr + "kn".   
    print "TWR: " + twr.  
    print "Mass: " + ship:mass + "tons".
    print "Gravity: " + g.
    if l=2 {
      steerroll1().
      steerpitch1().
      print "Landing Burn Alt: " + stopDist + "M".
      set stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
      set idealThrottle to stopDist / altit.	
    } 

    print "Latoff: " + latoff + "M".
    print "Lngoff: " + lngoff + "M".
    log t + ";" + maxthr + ";" + curthr + ";" + altit + ";" + latoff + ";" + lngoff to starhopper75hop.txt.
}

function detanking {
    print "Test status: " + teststatus.
    rcs off.
    toggle ag2.
    toggle ag3.
    toggle ag1.
    wait 1.
    toggle ag9.
    unlock throttle.
    wait 300.
    toggle ag2.
    toggle ag3.
    toggle ag1.
    wait 1.
    print 3/0.
}

function printing {
    clearscreen.
    print "Time from test beginning: " + testtime + " Seconds".
    print "Test status: " + teststatus.
    print "Goal: " + goal.
    print "Time(KSC): " + time:clock.
    wait 0.1.
}

function aborttest {
    lock latoff to 0.
    lock lngoff to 0.
    print "Abort".
    eng1:shutdown.
    eng2:shutdown.
    eng3:shutdown.
    ag1 on.
    lock throttle to 0.
    wait 1.
    unlock throttle.
    unlock steering.
    wait 1.
    set teststatus to "Detanking".
    detanking().
}

function steerpitch1 {
    wait 0.
    set pid to pidloop(0.08, 0.08, 0.08, -14,14).
    set pid:setpoint to 0.
    set ang to pid:update(time:seconds,lngoff).
    if ang < 0 {
        set y to ang+(-90).
    } else if ang > 0 {
        set y to ang-90.
    }

    return y.
}

function steerroll1 {
    wait 0.
    set pid to pidloop(0.19,0.14,0.1, -22,22).
    set pid:setpoint to 0.
    set pit to pid:update(time:seconds,latoff).
    if pit < 0 {
        set p to abs(pit).
    } else if pit > 0 {
        set p to -pit.
    }

    return p.
}

function errorVector {
 return getImpact():position - landingZone:position.
}

function getSteering {
 local errorVector is errorVector().
 local velVector is -ship:velocity:surface.
 local result is velVector + errorVector*errorScaling.

 if vang(result, velVector) > aoa
 {
   set result to velVector:normalized + tan(aoa)*errorVector:normalized.
 }

 return lookdirup(result, shiptop).
}

function getImpact {
  if addons:tr:hasimpact { return addons:tr:impactpos. }
    return ship:geoposition.
}