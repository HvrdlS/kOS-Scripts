set talt to ship:altitude - 107.
lock altit to ship:altitude - 108.
set g to kerbin:mu / kerbin:radius ^ 2.
set kp to 0.01.
set ki to 0.006.
set kd to 0.006.
LOCK accvec TO SHIP:SENSORS:ACC - SHIP:SENSORS:GRAV.
LOCK gforce TO accvec:MAG / g.
set pid to pidloop(kp, ki, kd).
lock steering to heading(90, 90).
set pid:setpoint to 1.04.
set rm to 1.
until rm = 0 {
 print "Initializing hardware...".
 wait 2.
 print "Welcome to Grasshopper OS 1.0!".
 print "Press 0 for:GO For Launch!".
 if rm = 1 {
     wait until ag10.
     set thrott to 1.
     lock throttle to thrott.
     until altit > talt {
         set thrott to thrott + pid:update(time:seconds, gforce).
        }

     when altit > talt then {
         set thrott to 0.
         lock throttle to thrott.
         set rm to 0.
        }
    }
}