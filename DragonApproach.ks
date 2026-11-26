@clobberbuiltins off.
clearscreen.
set steeringManager:maxstoppingtime to 0.05.
set T to vessel("ISS").
set missionstatus to "Awaiting for approach to ISS, controls are free".
lock TargetVector to T:orbit:position-ship:orbit:position.
on ag10 {
    abortofscript().
}

until TargetVector:mag < 7000 {
    clearscreen.
    print "Distance to ISS: " + TargetVector:mag + " Meters".
    print "Mission status: " + missionstatus.
    print "Press 10 to abort current program".
    wait 0.1.
}

set missionstatus to "Approaching with ISS, burn 1 till 300m".
approach().
run DragonDock.

function abortofscript {
    clearscreen.
    print "Program aborted".
    wait 2.
    print 3/0.
}


function approach {
    lock RelativeVelocity to ship:velocity:orbit-T:velocity:orbit.
    until (TargetVector:mag<300)
    {
        set DesiredVelocityVector to TargetVector/120.
        if (DesiredVelocityVector:mag>60)
        {
            set DesiredVelocityVector to DesiredVelocityVector:normalized*60.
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
    until vang(ship:facing:forevector, RelativeVelocity)<0.1 {
        clearscreen.
        print "Mission status: " + missionstatus.
        print "Press 10 to abort current program".
        print "Approach Velocity: " + vdot(RelativeVelocity,TargetVector:normalized).
        print "Target Distance: " + TargetVector:mag.
        wait 0.1.
    }

    print "Pointing through Relative Velocity".
    wait 1.
    until (RelativeVelocity:mag<0.1)
    {
        clearscreen.
        set ship:control:fore TO -RelativeVelocity:mag/2.
        print "Mission status: " + missionstatus.
        print "Press 10 to abort current program".
        print "Approach Velocity: " + vdot(RelativeVelocity,TargetVector:normalized).
        print "Target Distance: " + TargetVector:mag.
        wait 0.1.
    }

    set missionstatus to "Preparing for docking, steering unlocked".
    unlock steering.
    set ship:control:fore to 0.
    print "Approach complete.".
    wait 2.
}