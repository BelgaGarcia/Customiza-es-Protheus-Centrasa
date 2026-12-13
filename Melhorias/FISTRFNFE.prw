#include "totvs.ch"

User Function FISTRFNFE()
	AAdd(aRotina, {"Reenviar XML e DANFE", "U_ZRNFXML()", 0, 6, 0, NIL})
Return NIL

User Function ZRNFXML()
	custom.email.u_resendEmail()
Return NIL
