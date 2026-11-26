
set throt to 0.
lock throttle to throt. 

set RTLSPad to latlng(-0.271889737363644, -74.4578161186353).



set runmode to 0.



clearScreen.

set cF to facing.
lock steering to cF.

rcs on.
wait 4.
lights on.
toggle ag1.



when throttle = 0 then {
  set steeringmanager:maxstoppingtime to 5.
  set steeringmanager:pitchpid:kd to 2.
  set steeringmanager:yawpid:kd to 2.
  preserve.
}

when throttle > 0 then {
  set steeringmanager:maxstoppingtime to 1.
  set steeringmanager:pitchpid:kd to 1.
  set steeringmanager:yawpid:kd to 1.
  preserve.
}


set lngoff to (RTLSPad:lng - addons:tr:impactpos:lng) * 10472.
set latoff to (RTLSPad:lat - addons:tr:impactpos:lat) * 10472.

set targetDistOld to 0.
set impactPoint to addons:tr:impactpos.

lock steering to heading(RTLSPad:heading + 1, 0).
wait 12.
lock throttle to 1.
rcs off.
when throttle = 0 then {
  switch to 0.
  run HawkRTLSLanding.
}

when altitude > 4000 then {
  set lngoff to (RTLSPad:lng - addons:tr:impactpos:lng) * 10472.
  set latoff to (RTLSPad:lat - addons:tr:impactpos:lat) * 10472.
  wait 0.1.
  preserve.
}

when lngoff > 2000 then {
  lock throttle to 0.
}

when throttle > 0 then {
  when latoff < -20 then {
    lock steering to heading(RTLSPad:heading - 6, 1).
    preserve.
  }
}

when latoff > 20 then {
  lock steering to heading(RTLSPad:heading + 6, 1).
  preserve.
}

wait until ship:verticalspeed < -5.
  set runmode to 1.




