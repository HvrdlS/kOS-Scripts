@clobberbuiltins on.
clearscreen.
set T to vessel("ISS").
set tap to T:apoapsis+body:radius.
lock sap to ship:apoapsis+body:radius.
set steeringManager:maxstoppingtime to 0.05.
lock steering to prograde.
set missionstatus to "RCS Testing".
rcs on.
until vang(ship:facing:vector, ship:velocity:orbit) < 0.5 {
    printing().
}

on ag10 {
    abort().
}

checkthrust().
ag9 off.
wait 1.
print "Press 9 to come into next step".
wait 1.
until ag9 {
    printing().
}

noseconedeployment().
ag9 off.
wait 1.
print "Press 9 to come into next step".
until ag9 {
    printing().
}

b1().
ag9 off.
lock steering to prograde.
until checkang {
    clearscreen.
    print "Mission status: " + missionstatus.
    print "Angle: " + checkang + " Degrees".
    print "Press 10 to abort current program".
    wait 0.1.
}

b2().
lock TargetVector to T:orbit:position-ship:orbit:position.
until TargetVector:mag < 5000 {
    clearscreen.
    print "Distance to ISS: " + TargetVector:mag + " Meters".
    print "Mission status: " + missionstatus.
    print "Press 10 to abort current program".
    wait 0.1.
}

set missionstatus to "Approaching with ISS, burn 1 till 300m".
approach().
ag9 off.
until ag9 {
    print "Press 9 to come into next step".
    print "Mission status: " + missionstatus.
    print "Press 10 to abort current program".
}

set missionstatus to "Docking".
ag9 off.
dock().



function approach {
    set Target TO vessel("ISS").
    lock RelativeVelocity to ship:velocity:orbit-Target:velocity:orbit.
    until (TargetVector:mag<300)
    {
        set DesiredVelocityVector to TargetVector:mag/150.
        if (DesiredVelocityVector:mag>40)
        {
            set DesiredVelocityVector to DesiredVelocityVector:normalized*40.
        }

        set CorrectionVector to DesiredVelocityVector - RelativeVelocity.
        lock steering to CorrectionVector.
        if (vang(CorrectionVector,ship:facing:forevector)<1)
        {
            set ship:control:fore TO min(CorrectionVector:mag/10, 1).
        }
        ELSE
        {
            set ship:control:fore TO 0.
        }
    
        clearscreen.
        print "Approach Velocity: " + vdot(RelativeVelocity,TargetVector:normalized).
        print "Target Distance: " + TargetVector:mag.
        print "Mission status: " + missionstatus.
        print "Press 10 to abort current program".      
    }
    
    set missionstatus to "Canceling velocity to 0".
    set ship:control:fore TO 0.
    lock steering to RelativeVelocity.
    wait until vang(ship:facing:forevector, RelativeVelocity)<0.25.
    until (RelativeVelocity:mag<0.1)
    {
        clearscreen.
        set ship:control:fore TO RelativeVelocity:mag/2.
        print "Mission status: " + missionstatus.
        print "Press 10 to abort current program".
        print "Approach Velocity: " + vdot(RelativeVelocity,TargetVector:normalized).
        print "Target Distance: " + TargetVector:mag.
        wait 0.1.
    }

    set missionstatus to "Preparing for docking".
    set ship:control:fore TO 0.
    clearscreen.
    print "Approach complete.".
}



function dock {
    set TargetPort to Target:partsdubbed("TargetPort")[0].
    set MyPort to Ship:partsdubbed("MyPort")[0].
    set TargetVector to TargetPort:position-MyPort:position.
    lock steering to lookdirup(TargetVector, TargetPort:facing:upvector).
    wait 10.
    set starpid to pidloop(0.01, 0, 1).
    set toppid to pidloop(0.01, 0, 1).
    set forepid to pidloop(0.05, 0, 1).
    until ship:status = "Docked" {
        set DockingFore to TargetPort:facing:forevector.
        set DockingTop to TargetPort:facing:upvector.
        set DockingStar to TargetPort:facing:starvector.      
        set TargetVector to TargetPort:position-MyPort:position-DockingFore*3.
        set TopProjection to vdot(-TargetVector:normalized, DockingTop).
        set StarProjection to vdot(-TargetVector:normalized, DockingStar).
        set ForeProjection to vdot(-TargetVector:normalized, DockingFore).
        SET TopAngle to arctan2(TopProjection, ForeProjection).
        SET StarAngle to arctan2(StarProjection, ForeProjection).
        if (abs(TopAngle)>90)
        {
            set toppid:kp to 0.	
            set toppid:kp to -1.	
        }
        else
        {
            set toppid:kd to 0.05.
            set toppid:kd to 1.	
        }
        
        if (abs(StarAngle)>90)
        {
            set starpid:kd to 2.	
        }
        else
        {
            set starpid:kd to 1.
        }	
        
        if (TargetVector:mag>250)
        {
            set starpid:kp to 0.	
            set toppid:kp to 0.
        }
        else
        {
            set starpid:kp to 0.1.	
            set toppid:kp to 0.1.
        }		
            
        set ship:control:top to toppid:update(time:seconds, TopAngle).
        set ship:control:starboard to starpid:update(time:seconds, -StarAngle).
        if (abs(TopAngle)<3) and (abs(StarAngle)<3)
        {
            set ship:control:fore to forepid:update(time:seconds, -(TargetVector:mag)).
        }
        else
        {
            set ship:control:fore to forepid:update(time:seconds, (150-TargetVector:mag)).
        }

        clearscreen.
        print "TopAngle: " + TopAngle.
        print "StarAngle: " + StarAngle.	
        print "Top: " + ship:control:top.	
        print "Starboard: " + ship:control:starboard.
        print "Fore: " + ship:control:fore.
        print "Mission status: " + missionstatus.
        print "Press 10 to abort current program".
    }
    
    print "Docking completed".
    set ship:control:fore to 0.
    set ship:control:top to 0.
    set ship:control:star to 0.
    rcs off.
}



function abort {
    clearscreen.
    print "Program aborted".
    wait 2.
    print 3/0.
}


function printing {
    clearscreen.
    print "Mission status: " + missionstatus.
    print "Press 10 to abort current program".
    wait 1.
}


function checkthrust {
    set accvec to ship:sensors:acc - ship:sensors:grav.
    set accel to accvec:mag.
    set rcsthrust to accel*ship:mass.
    print "Press 9 to come into next step".
    ag9 off.
    wait 2.
    until ag9 {
        printing().
    }

    set go to 1.
    when go = 1 then {
        print "Beginning thrust force test".
        set ship:control:fore to 1.
        set testtime to 2.
        set c to time:seconds.
        set t to time:seconds-c.
        until t > testtime {
            clearscreen.
            set accvec to ship:sensors:acc - ship:sensors:grav.
            set accel to accvec:mag.
            set rcsthrust to accel*ship:mass.
            set t to time:seconds-c.
            print "RCS Thrust: " + rcsthrust + " kN".
            print "test Duration: " + t + " Seconds".
            wait 0.01.
        }

        set ship:control:fore to 0.
        print "Test Completed".
        set missionstatus to "Nosecone deployment.".
        set go to 0.
    }

}


function noseconedeployment {
    set noseconehinge to ship:partsdubbed("nosehinge")[0].
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    wait 0.1.
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Traverse Rate", 5).
    set n to 188.
    set c to time:seconds + n.
    set t to c - time:seconds.
    until t < 0.00001 {
        clearscreen.
        set t to c - time:seconds.
        print "Left to nosecone opening: " + t + " seconds...".
        wait 0.01.
    }

    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", 90).
    until noseconehinge:getmodule("ModuleRoboticServoHinge"):getfield("Current Angle") = 90 {
        print("Nosecone Angle is " + noseconehinge:getmodule("ModuleRoboticServoHinge"):getfield("Current Angle") + " Degrees").
        print("Difference between deployed and current is " + (90 - noseconehinge:getmodule("ModuleRoboticServoHinge"):getfield("Current Angle")) + " Degrees").
    }

    print "Nosecone deployed".
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
    set missionstatus to "Burn 1".
}


function b1 {
    wait 0.
    set TargetAp to ship:apoapsis + body:radius.
    lock ap to ship:apoapsis + body:radius.
    set smja to (ap + TargetAp) / 2.
    set targetvel to sqrt(body:mu*((2/ap)-(1/smja))).
    print targetvel.
    set maneuvertime to time + eta:apoapsis.
    set apvel to velocityat(ship, maneuvertime):orbit:mag.
    print apvel.
    set needvel to targetvel - apvel.
    print needvel.
    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
    set max_acc to accel.
    set burn_duration to nd:deltav:mag/max_acc.
    print "Crude Estimated burn duration: " + round(burn_duration) + "s".
    lock steering to prograde.
    wait until nd:eta <= (burn_duration/2 + 60).
    set np to nd:deltav. //points to node, don't care about the roll direction.
    lock steering to np.

    //now we need to wait until the burn vector and ship's facing are aligned
    wait until vang(np, ship:facing:vector) < 0.25.

    //the ship is facing the right direction, let's wait for our burn time
    wait until nd:eta <= (burn_duration/2).
    //we only need to lock throttle once to a certain variable in the beginning of the loop, and adjust only the variable itself inside it
    set ship:control:fore to 0.

    set done to False.
    //initial deltav
    set dv0 to nd:deltav.
    until done
    {
        set max_acc to accel.
        //throttle is 100% until there is less than 1 second of time left to burn
        //when there is less than 1 second - decrease the throttle linearly
        set ship:control:fore to min(nd:deltav:mag/max_acc, 1).

        //here's the tricky part, we need to cut the throttle as soon as our nd:deltav and initial deltav start facing opposite directions
        //this check is done via checking the dot product of those 2 vectors
        if vdot(dv0, nd:deltav) < 0
        {
            print "End burn, remain dv " + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
            set ship:control:fore to 0.
            break.
        }

        //we have very little left to burn, less then 0.1m/s
        if nd:deltav:mag < 0.1
        {
            print "Finalizing burn, remain dv " + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
            //we burn slowly until our node vector starts to drift significantly from initial vector
            //this usually means we are on point
            wait until vdot(dv0, nd:deltav) < 0.5.

            set ship:control:fore to 0.
            print "End burn, remain dv " + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
            set done to True.
        }
    }
    unlock steering.
    unlock throttle.
    wait 1.
    remove nd.
    set ship:control:pilotmainthrottle to 0.
    set missionstatus to "Burn 2".
}

function b2 {
    wait 0.
    set TargetAp to T:apoapsis + body:radius+9000.
    set ap to ship:apoapsis + body:radius.
    set smja to (ap + TargetAp) / 2.
    set targetvel to sqrt(body:mu*((2/ap)-(1/smja))).
    print targetvel.
    set now to time:seconds + 50.
    set maneuvertime to now.
    set apvel to velocityat(ship, maneuvertime):orbit:mag.
    print apvel.
    set needvel to targetvel - apvel.
    print needvel.
    set nd to node(maneuvertime, 0, 0, needvel).
    add nd.
    set max_acc to accel.
    set burn_duration to nd:deltav:mag/max_acc.
    print "Crude Estimated burn duration: " + round(burn_duration) + "s".
    lock steering to prograde.
    wait until nd:eta <= (burn_duration/2 + 60).
    set np to nd:deltav. //points to node, don't care about the roll direction.
    lock steering to np.

    //now we need to wait until the burn vector and ship's facing are aligned
    wait until vang(np, ship:facing:vector) < 0.25.

    //the ship is facing the right direction, let's wait for our burn time
    wait until nd:eta <= (burn_duration/2).
    //we only need to lock throttle once to a certain variable in the beginning of the loop, and adjust only the variable itself inside it
    set ship:control:fore to 0.

    set done to False.
    //initial deltav
    set dv0 to nd:deltav.
    until done
    {
        set max_acc to accel.
        //throttle is 100% until there is less than 1 second of time left to burn
        //when there is less than 1 second - decrease the throttle linearly
        set ship:control:fore to min(nd:deltav:mag/max_acc, 1).

        //here's the tricky part, we need to cut the throttle as soon as our nd:deltav and initial deltav start facing opposite directions
        //this check is done via checking the dot product of those 2 vectors
        if vdot(dv0, nd:deltav) < 0
        {
            print "End burn, remain dv " + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
            set ship:control:fore to 0.
            break.
        }

        //we have very little left to burn, less then 0.1m/s
        if nd:deltav:mag < 0.1
        {
            print "Finalizing burn, remain dv " + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
            //we burn slowly until our node vector starts to drift significantly from initial vector
            //this usually means we are on point
            wait until vdot(dv0, nd:deltav) < 0.5.

            set ship:control:fore to 0.
            print "End burn, remain dv " + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
            set done to True.
        }
    }
    unlock steering.
    unlock throttle.
    wait 1.
    remove nd.
    set ship:control:pilotmainthrottle to 0.
    set missionstatus to "Awaiting for approach to ISS".
}

function calcangle {
    set sa to (2*body("Kerbin"):radius + T:altitude + ship:altitude)/2.
    set ta to body("Kerbin"):radius + T:altitude.
    print sa.
    print ta.
    return 180*(1-(sa/ta)^1.5).
}

function checkang {
    set VecS to ship:position - body("Kerbin"):position.
    set VecT to T:position - body("Kerbin"):position.
    set VecHV to vxcl(ship:up:vector, ship:velocity:orbit).
    set VecST to T:position - ship:position.
    set t_angle to calcangle.
    set cur_angle to vang(VecT, VecS).
    set targetang to 3.1415*(1-1/2*sqrt(2)*sqrt(sap/tap+1)^3).
    if vang(Vect, VecS)>90 {
        set cur_angle to -cur_angle.
    }
    
    print (cur_angle - t_angle).
    print targetang.
    return (cur_angle - t_angle) < targetang + 0.6 and (cur_angle - t_angle) > targetang - 0.5.
}