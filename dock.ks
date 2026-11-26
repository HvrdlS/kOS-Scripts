set Target to vessel("Iss").
//Устанавливаем стыковочные порты целевого и нашего корабля.
//Здесь просто самый первый порт, но можно искать их по индексу или по тагу.
set TargetPort TO Target:partsdubbed("TargetPort")[0].
set MyPort TO SHIP:partsdubbed("MyPort")[0].
set TargetVector TO TargetPort:position-MyPort:position.
lock steering to lookdirup(TargetVector, TargetPort:facing:upvector).
WAIT 10.
RCS ON.
SET STARPID TO PIDLOOP(0.01, 0, 1).
SET TOPPID TO PIDLOOP(0.01, 0, 1).
set FOREPID TO PIDLOOP(0.05, 0, 1).
lock steering to lookdirup(TargetVector, TargetPort:facing:upvector).

//выполняем этот цикл до момента стыковки
UNTIL ship:status = "Docked" {

	//Это вектора вперед, вправо и вверх стыковочного порта корабля-цели
	SET DockingFORE TO TargetPort:FACING:FOREVECTOR.
	SET DockingTOP TO TargetPort:FACING:UPVECTOR.
	SET DockingSTAR TO TargetPort:FACING:STARVECTOR.
	
	//Вектор прицеливания нашим портом ставим на 3 м за порт цели.
	SET TargetVector TO TargetPort:position-MyPort:position-DockingFore*3.
	//Смотрим портом на целевой порт, вектора вверх обоих портов подкручиваем до максимального совмещения.
    set steering to lookdirup(TargetVector, TargetPort:facing:upvector).
	// Считаем проекции таргетвектора на оси порта корабля-цели. 
	SET TopProjection TO vdot(-TargetVector:NORMALIZED, DockingTOP).
	SET STARProjection TO vdot(-TargetVector:NORMALIZED, DockingSTAR).
	SET FOREProjection TO vdot(-TargetVector:NORMALIZED, DockingFORE).
    
	//Считаем ветрикальный и горизонтальный углы отклонения от центральной оси порта корабля-цели
	SET TopAngle TO ARCTAN2(TopProjection, FOREProjection).
	SET StarAngle TO ARCTAN2(STARProjection, FOREProjection).
	//Шаманство с пид-регуляторами на случай старта стыковки из задней полусферы порта станции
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
		
	//Связываем RCS с углами отклонения через пидлуп.
	SET SHIP:CONTROL:TOP TO toppid:update(time:seconds, TopAngle).
	set ship:control:starboard to starpid:update(time:seconds, -StarAngle).

	//Если углы отклонения менее 3 градусов, то идем на стыковку
	//Если более - стараемся держать расстояние около 30 м.
	if (abs(TopAngle)<3) and (abs(StarAngle)<3)
	{
		set ship:control:fore to forepid:update(time:seconds, -(TargetVector:mag)).
	}
	else
	{
		set ship:control:fore to forepid:update(time:seconds, (150-TargetVector:mag)).
	}

	//Выводим инфу на экран
	clearscreen.
	print "TopAngle: " + TopAngle.
	print "StarAngle: " + StarAngle.	
	print "TOP: " + ship:control:top.	
	print "STARBOARD: " + ship:control:starboard.
}
 
print "Docking completed".
SET SHIP:CONTROL:TOP TO 0.
SET SHIP:CONTROL:STARBOARD TO 0.
SET SHIP:CONTROL:FORE TO 0.
RCS OFF.