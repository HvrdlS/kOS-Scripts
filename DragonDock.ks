@clobberbuiltins off.
clearscreen.
set steeringManager:maxstoppingtime to 0.05.
set T to vessel("ISS").
set TargetPort to T:partsdubbed("TargetPort")[0].
set MyPort to Ship:partsdubbed("MyPort")[0].
lock RelativeVelocity to ship:velocity:orbit-Target:velocity:orbit.
set TargetVector to TargetPort:position-MyPort:position.
set missionstatus to "Preparing for docking".
unlock steering.
ag9 off.
until ag9 {
    clearscreen.
    print "Press 9 to come into next step".
    print "Mission status: " + missionstatus.
    print "Press 10 to abort current program".
}

set missionstatus to "Docking".
ag9 off.
dock().

on ag10 {
    abortofscript().
}

function abortofscript {
    clearscreen.
    print "Program aborted".
    set missionstatus to "Canceling velocity to 0".
    set ship:control:fore TO 0.
    lock steering to RelativeVelocity.
    wait until vang(ship:facing:forevector, RelativeVelocity)<0.25.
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
    print 3/0.
}


function dock {
    lock steering to lookdirup(TargetVector, TargetPort:facing:upvector).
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
            set toppid:kp to 0.15.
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