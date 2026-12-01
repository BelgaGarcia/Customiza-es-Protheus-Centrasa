#Include "Protheus.ch"

/*/ {Protheus.doc} MA103OPC

Ponto de entrada adicionar item no menu documento de entrada

@type function
@author Elcilei Lopes - DSM
@since 26/09/2024
@version P12
@database ORACLE

@history 12/12/2025, Elcilei Lopes - DSM, Adicionar a chamada da rotina de refaturamento
@history 22/10/2026, Gabriel Goncalves, SMUD 13357 - Submenu Copia NF Gerencial com Conversao Legado (Antiga) e Conversao Gerencial x Fiscal

@see : https://tdn.totvs.com/pages/releaseview.action?pageId=6085341
/*/
User Function MA103OPC()
	Local aRet                  := {}
	Local aSubGerencial			:= {}
	Local lLigaNotaGerencial    := GetNewPar("ZM_NFGEREN",.F.)
	Local lLigaRetIndustrial	:= GetNewPar("FS_RETINDN",.F.)
	Local lLigaRefaturamento	:= GetNewPar("FS_LREFATM",.F.)

	If ( lLigaNotaGerencial == .T.)
		aAdd(aSubGerencial,{"Conversao Legado (Antiga)", "compras.entrada.u_Notagerencial", 0, 5})

		If ( Findfunction("compras.entrada.u_conversaoGerencial") )
			aAdd(aSubGerencial,{"Conversao Gerencial x Fiscal", "compras.entrada.u_conversaoGerencial", 0, 5})
		Endif

		aAdd(aRet,{"Copia NF Gerencial", aSubGerencial, 0, 5})
	Endif

	If (lLigaRetIndustrial == .T.) .And. ( Findfunction("compras.entrada.u_devolucaoIndustrializacao") )
		aAdd(aRet,{"Devolucao do Retorno", "compras.entrada.u_devolucaoIndustrializacao", 0, 3})
	Endif

	If (lLigaRefaturamento == .T.) .And. ( Findfunction("compras.entrada.refaturamento.u_GerarRefaturamento") )
		aAdd(aRet,{"Refaturamento Centrasa", "compras.entrada.refaturamento.u_GerarRefaturamento", 0, 4})
	Endif
Return aRet
