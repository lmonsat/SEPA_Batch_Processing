//SEPAJCL       JOB 1,NOTIFY=&SYSUID
//*----+----1----+----2----+----3----+----4----+----5----+----6----+----7--
//***********************************************/
//*
//* Delete the TRX file if already created
//* And set the CC=0 to avoid getting cc=0008,
//* If TRX has not been created
//***********************************************/
//DELTRX      EXEC PGM=IDCAMS
//SYSPRINT     DD SYSOUT=*
//PDS          DD DSN=&SYSUID..SEPA,
//             DISP=SHR
//SYSIN        DD *,SYMBOLS=JCLONLY
  DELETE &SYSUID..SEPA(TRX) FILE(PDS)
  IF LASTCC = 8 THEN SET MAXCC = 0
/*
//***********************************************/
//*
//* Execution of the REXX script to generate SEPA transaction /
//***********************************************/
//REXX1       EXEC PGM=IRXJCL,PARM='GENSEPA'
//SYSEXEC      DD DSN=&SYSUID..REXX,DISP=SHR
//SEPAIN       DD DSN=&SYSUID..SEPA(TRX),DISP=MOD
//LISTACCT     DD DSN=&SYSUID..ACCOUNT(IBANLIST),DISP=MOD
//SYSTSPRT     DD SYSOUT=*,OUTLIM=1000
//SYSOUT       DD SYSOUT=*,OUTLIM=1000
//SYSIN        DD DUMMY
//***********************************************/
