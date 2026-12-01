#Include "Protheus.ch"

/*/ {Protheus.doc} MT103EXC

Ponto de entrada para validar exclusão Documento entrada

@type function
@author Elcilei Lopes - DSM
@since 09/12/2024
@version P12
@database ORACLE

@history 22/10/2026, Gabriel Goncalves, SMUD 13357 - Validar estorno do saldo gerencial

@see : https://tdn.totvs.com/pages/releaseview.action?pageId=184781713
/*/
User Function MT103EXC()
	Local lRet                  := .T.                          as logical
	Local lLigExcRefaturamento  := GetNewPar("FS_LEXCREF",.F.)  as logical
	Local lLigaNotaGerencial	:= GetNewPar("ZM_NFGEREN",.F.)	as logical

	If ( lLigExcRefaturamento == .T. ) .And. ( Findfunction("compras.entrada.refaturamento.u_verificaExisteRefaturamento") )
		lRet := compras.entrada.refaturamento.u_verificaExisteRefaturamento()
	Endif

	If ( lRet == .T. ) .And. ( lLigaNotaGerencial == .T. ) .And. ( Findfunction("estoque.movimentointerno.u_validaEstornoGerencial") )
		lRet := estoque.movimentointerno.u_validaEstornoGerencial()
	Endif
Return lRet
