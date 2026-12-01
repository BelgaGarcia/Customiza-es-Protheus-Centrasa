#Include "Protheus.ch"

/*/ {Protheus.doc} SD1100E

Ponto de entrada na exclusão do documento de entrada, para cada item antes de apagar o SD1

@type function
@author Gabriel Gonçalves
@since 22/10/2026
@version P12
@database ORACLE

@See compras.entrada.estornoGerencialDocumento()
@see : https://tdn.totvs.com/x/7Ntc
/*/
User Function SD1100E()
	Local lLigaNotaGerencial	:= GetNewPar("ZM_NFGEREN",.F.)	as logical

	If ( lLigaNotaGerencial == .T. ) .And. ( Findfunction("compras.entrada.u_estornoGerencialDocumento") )
		compras.entrada.u_estornoGerencialDocumento()
	Endif
Return
