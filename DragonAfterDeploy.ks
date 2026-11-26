clearscreen.
set steeringManager:maxstoppingtime to 0.03.
wait 5.
lock steering to vcrs(up:vector, velocity:orbit).
set missionstatus to "Nosecone deployment awaiting".
rcs on.
until vang(ship:facing:vector, vcrs(up:vector, velocity:orbit)) < 1 {
    printing().
}

on ag10 {
    abortprogram().
}

set timetodeploy to 150.
set ti to time:seconds.
lock ti1 to (ti + timetodeploy)-time:seconds.
until ti1 < 0.1 {
    printing().
    print "Nosecone deployment in" + ti1 + " seconds".
}

ag9 off.
noseconedeployment().
set missionstatus to "RCS testing awaiting".
until ag9 {
    printing().
}

ag9 off.
checkthrust().
unlock steering.
unlock throttle.
print "Crew Dragon is tested and ready for flight".


function abortprogram {
    clearscreen.
    print "Program aborted".
    shutdown.
}


function printing {
    clearscreen.
    print "Mission status: " + missionstatus.
    print "Press 10 to abort current program".
}


function checkthrust {
    set accvec to ship:sensors:acc - ship:sensors:grav.
    set accel to accvec:mag.
    set rcsthrust to accel*ship:mass.
    print "Press 9 to come into next step".
    wait 2.
    until ag9 {
        printing().
    }

    print "Beginning thrust force test".
    set ship:control:fore to -1.
    set testtime to 2.
    set c to time:seconds.
    set t to time:seconds-c.
    until t > testtime {
        set accvec to ship:sensors:acc - ship:sensors:grav.
        set accel to accvec:mag.
        set rcsthrust to accel*ship:mass.
        set t to time:seconds-c.
        print "RCS Thrust: " + round(rcsthrust,1) + " kN".
        print "test Duration: " + round(t,1) + " Seconds".
    }

    set ship:control:fore to 0.
    print "Test Completed".
}


function noseconedeployment {
    set noseconehinge to ship:partsdubbed("nosehinge")[0].
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 0).
    wait 0.5.
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Traverse Rate", 1).
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", 0).
    until noseconehinge:getmodule("ModuleRoboticServoHinge"):getfield("Current Angle") = 0 {
        print("Nosecone Angle is " + round((noseconehinge:getmodule("ModuleRoboticServoHinge"):getfield("Current Angle")), 1) + " Degrees").
        print("Difference between deployed and current is " + (0 - round(noseconehinge:getmodule("ModuleRoboticServoHinge"):getfield("Current Angle"),1)) + " Degrees").
    }

    print "Nosecone deployed".
    wait 3.
    noseconehinge:getmodule("ModuleRoboticServoHinge"):setfield("Locked", 1).
}