#include "totvs.ch"

/*/{Protheus.doc} FSFISR01

Relatorio Fiscais de Notas (Entradas / Saidas)

@type Function
@author Gabriel Goncalves
@since 05/11/2025
@version P12
@database Oracle

/*/
User Function FSCUSTOMR01()
    Local nOpcao    := 0    as integer

    nOpcao  := Aviso("Relatórios de Entradas e Saidas - Centrasa","Qual tipo de relatório deseja imprimir?",{"Entrada","Saida"})

    If nOpcao == 1
       custom.relatorios.u_relEntradas()
    ElseIf nOpcao == 2
        custom.relatorios.u_relSaidas()
    EndIf
Return
