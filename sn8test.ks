function steerroll1 {
    wait 0.
    set pid to pidloop(0.2, 0.08, 0.1, -20,20).
    set pid:setpoint to 0.
    set ang to pid:update(time:seconds,lngoff).
    if ang < 0 {
        set y to ang+(-90).
    } else if ang > 0 {
        set y to ang-90.
    }

    return y.
}

function steerpitch1 {
    wait 0.
    set pid to pidloop(50,25,25, -15,15).
    set pid:setpoint to 0.
    set pit to pid:update(time:seconds,latoff).
    if pit < 0 {
        set p to abs(pit).
    } else if pit > 0 {
        set p to -pit.
    }

    return p.
}

function hopprinting {
    clearscreen. 
    if l=2 {
      steerroll1().
      steerpitch1().
    } 

    print "Latoff: " + latoff + "M".
    print "Lngoff: " + lngoff + "M".
    print pit.
    print y.
}

set landingZone to latlng(-5.4655,-84.0333).
lock altit to alt:radar-15.
lock latoff to (landingZone:lat-addons:tr:impactpos:lat)*10472.
lock lngoff to (landingZone:lng-addons:tr:impactpos:lng)*10472.
set l to 2.
set partlist to ship:partsnamed("hinge.01").
partlist[3]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -15).
partlist[2]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -15).
partlist[0]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -15).
partlist[1]:getmodule("ModuleRoboticServoHinge"):setfield("Target Angle", -15).
ag6 off.
lock steering to up + r(0,steerroll1,270+steerpitch1).
until altit < 400 {
    hopprinting().
}