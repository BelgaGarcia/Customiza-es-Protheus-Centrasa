#Include "totvs.ch"
#Include "topconn.ch"

User Function xPesqOPLT(cPerg)

Local aPergs 	:= {}
Local aResps	:= {}
Local aLotes	:= {}
Local c_Alias	:= GetNextAlias()

Private cArmE1	:= ""

cPerg := Iif(cPerg == Nil,"",cPerg)

                                        
Aadd(aPergs, {1,"Etiqueta",Space(TamSX3("B8_LOTECTL")[1]),"@!","","","", 50, .F.}) 
Aadd(aPergs, {1,"Ordem Producao",Space(TamSX3("D3_OP")[1]),"@!","","SC2","", 50, .F.}) 
Aadd(aPergs, {1,"Nota Fiscal",Space(TamSX3("F1_DOC")[1]),"@!","","SF1","", 50, .F.}) 
Aadd(aPergs, {1,"Cliente" ,Space(TamSX3("B8_NUMLOTE")[1]),"@!","Vazio().Or.ExistCpo('SA1',MV_PAR04)","CLIXX","", 50, .F.}) 

If ParamBox(aPergs,"Parâmetros",@aResps)	

	cQuery := "SELECT B8_PRODUTO, B8_LOCAL, B8_ORIGLAN "+CRLF
	cQuery += "FROM "+RetSQLName("SB8")+" B8 "+CRLF
	cQuery += "WHERE B8.D_E_L_E_T_ = ' ' "+CRLF
	cQuery += "AND B8.B8_ORIGLAN = 'NF' AND B8.B8_LOTECTL = '"+aResps[1]+"'"+CRLF

	Iif(Select(c_Alias) > 0,(c_Alias)->(DbCloseArea()),)
	cQuery := ChangeQuery(cQuery)
	TcQuery cQuery New Alias (c_Alias)

	dbSelectArea(c_Alias)

	If !(c_Alias)->(Eof())
		While (c_Alias)->(!EOF())
			cArmE1 := (c_Alias)->B8_LOCAL
		(c_Alias)->(DbSkip())
		EndDo
	EndIf

	If !Empty(aResps[2])
		SD4->(DbSetOrder(2))//D4_FILIAL+D4_OP+D4_COD+D4_LOCAL
		If SD4->(DbSeek(xFilial("SD4")+Alltrim(aResps[2])))
			While SD4->(!EOF()) .And. xFilial("SD4")+aResps[2] == SD4->(D4_FILIAL+D4_OP)
				If Rastro(SD4->D4_COD,"S")
					If !Empty(SD4->D4_LOTECTL)
						aAdd(aLotes,SD4->D4_LOTECTL)
					EndIf	
				EndIf
				SD4->(DbSkip())
			EndDo
		EndIf   
	ElseIf !Empty(aResps[3])
		SD1->(DbSetOrder(1))
		If SD1->(DbSeek(xFilial("SD1")+aResps[3]))
			While SD1->(!EOF()) .And. xFilial("SD1")+aResps[3] == SD1->(D1_FILIAL+D1_DOC)
				If Rastro(SD1->D1_COD,"S") .And. Iif(Empty(aResps[4]),.T.,aResps[4] == SD1->D1_XXPROPR)
					If !Empty(SD1->D1_LOTECTL)
						aAdd(aLotes,SD1->D1_LOTECTL)
					EndIf	
				EndIf
				SD1->(DbSkip())
			EndDo
		EndIf   
	EndIf

	u_xRastroLt(.T.,aResps[1],IIf(!Empty(aResps[4]),aResps[4],Nil),,aLotes)

EndIf                                           
         
If !Empty(cPerg)
	Pergunte(cPerg,.F.)
EndIf

Pergunte("MTA650",.F.)

Return() 
