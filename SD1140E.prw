#Include "Protheus.ch"

/*/ {Protheus.doc} SD1140E

Ponto de entrada na exclusão da pré-nota (MATA140), antes de apagar SF1/SD1

@type function
@author Gabriel Gonçalves
@since 22/10/2026
@version P12
@database ORACLE

@See compras.entrada.estornoGerencialPreNota()
/*/
User Function SD1140E()
	Local lLigaNotaGerencial	:= GetNewPar("ZM_NFGEREN",.F.)	as logical

	If ( lLigaNotaGerencial == .T. ) .And. ( Findfunction("compras.entrada.u_estornoGerencialPreNota") )
		compras.entrada.u_estornoGerencialPreNota()
	Endif
Return
