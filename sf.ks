clearscreen.
print "Press 0 for start!".
set targettime to 141.
wait until ag10.
stage.
wait 1.
lock throttle to 0.01.
wait 2.
lock throttle to 1.
set now to time.
lock t to time - now.
wait targettime.
lock timeleft to targettime - t.
print timeleft.