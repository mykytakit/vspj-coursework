T0 = 'A'
CH1 = T0
T1 = 'A'
CH2 = T1
T2 = 42
NUM = T2
T3 = 1
FLAG = T3
T4 = 40
T5 = NUM > T4
T6 = 1
T7 = FLAG == T6
T8 = T5 & T7
T9 = 50
T10 = NUM < T9
T11 = T8 | T10
if not T11 goto L1
T12 = 'X'
CH1 = T12
T13 = 1
T14 = NUM + T13
NUM = T14
goto L2
L1:
T15 = 'Y'
CH1 = T15
T16 = 1
T17 = NUM - T16
NUM = T17
L2:
T18 = 'X'
T19 = CH1 == T18
if not T19 goto L3
T20 = 0
FLAG = T20
goto L4
L3:
T21 = 1
FLAG = T21
L4:
