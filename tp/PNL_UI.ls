/PROG  PNL_UI
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "Pendant panel";
PROG_SIZE	= 0;
CREATE		= DATE 26-12-05  TIME 12:00:00;
MODIFIED	= DATE 26-12-05  TIME 12:00:00;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 24;
MEMORY_SIZE	= 0;
PROTECT		= READ_WRITE;
TCD:  STACK_SIZE	= 0,
      TASK_PRIORITY	= 50,
      TIME_SLICE	= 0,
      BUSY_LAMP_OFF	= 0,
      ABORT_REQUEST	= 0,
      PAUSE_REQUEST	= 0;
DEFAULT_GROUP	= 1,*,*,*,*;
CONTROL_CODE	= 00000000 00000000;
/MN
   1:  R[140]=0 ;
   2:  R[141]=0 ;
   3:  R[142]=16 ;
   4:  CALL PNL_ACT('VERSION',1) ;
   5:  IF R[142]<>0,JMP LBL[90] ;
   6:  CALL PNL_ACT('START',0) ;
   7:  IF R[142]<>0,JMP LBL[90] ;
   8:  R[141]=1 ;
   9:  MESSAGE[Open page PNL.STM] ;
  10:  MESSAGE[Keep SHIFT held] ;
  11:  LBL[10] ;
  12:  IF R[141]=99,JMP LBL[99] ;
  13:  IF R[140]=0,JMP LBL[20] ;
  14:  CALL PNL_ACT('REQ',0) ;
  15:  R[140]=0 ;
  16:  JMP LBL[10] ;
  17:  LBL[20] ;
  18:  WAIT    .20(sec) ;
  19:  JMP LBL[10] ;
  20:  LBL[90] ;
  21:  MESSAGE[Panel not started] ;
  22:  MESSAGE[Reason: see R142] ;
  23:  R[141]=99 ;
  24:  LBL[99] ;
/POS
/END
