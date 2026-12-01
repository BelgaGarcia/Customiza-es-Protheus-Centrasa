#Include "Protheus.ch"

/*/ {Protheus.doc} MT140LOK

Ponto de entrada de validação da linha da pré-nota (MATA140)

@type function
@author Gabriel Gonçalves
@since 22/10/2026
@version P12
@database ORACLE

@See compras.entrada.validaItemConversaoGerencial()
/*/
User Function MT140LOK()
	Local lRet					:= .T.							as logical
	Local lLigaNotaGerencial	:= GetNewPar("ZM_NFGEREN",.F.)	as logical

	If ( lLigaNotaGerencial == .T. ) .And. ( Findfunction("compras.entrada.u_validaItemConversaoGerencial") )
		lRet := compras.entrada.u_validaItemConversaoGerencial()
	Endif
Return lRet
