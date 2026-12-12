#Include "TOTVS.CH"
#include "topconn.ch"

User Function xRastroLt(lTela,cLotectl,cCliente,cPosicoes,aLotePad,cArmz)

Local aResult		:= {}
Local aTLotes		:= {}
Local cNivel
Local nX,nZ,nY,nW
Local nPosSldL		:= 2
Local nPosNFE		:= 3
Local nPosEmp		:= 5
Local nPosReq		:= 6
Local nPosPV		:= 7
Local nPosNFS		:= 8
Local nPosP10 		:= 9
Local aBusca		:= {}
Local a_AreaSc2
Local c_NvlCli		:= "0"
Local c_NvlPrd 		:= "0"
Local c_NvlOP		:= "0"
Local c_CodOP		:= ""
Local c_Img			:= ""
Local c_ArmQld		:= GetMv("MV_CQ")

Private a_RecsTbl	:= {}
cPosicoes 	:= Iif(cPosicoes == Nil,"23456789",cPosicoes)
aLotePad  	:= Iif(aLotePad == Nil,{},aLotePad)
//a_RecsTbl	:= fRetRecs(cLotectl)
aTLotes 	:= VerMovLote(cLotectl,cCliente,cPosicoes,aLotePad,cArmz)

If lTela

    If Len(aTLotes) > 0
	DEFINE DIALOG oDlgLt TITLE "Rastreabilidade de Etiqueta" FROM 180,180 TO 680,750 PIXEL

    // Cria a Tree
    oTree := DbTree():New(0,0,235,288,oDlgLt,,,.T.)

	cNivel  := "001"
	cPriNiv := cNivel

		For nZ := 1 To Len(aTLotes)

	        // Insere itens
	    	cNivIni := cNivel

		    cLotectl := aTLotes[nZ][1] //aTLotes[nZ][Len(aTLotes[nZ])]

		    aResult  := aClone(aTLotes[nZ])

		    nQtdOri := 0
		    oTree:AddItem("Etiqueta: "+cLotectl+Space(100),cNivel,"ARMAZEM",,,,1)
			If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
			    oTree:AddItem("Saldos Por Lote",cNivel,"FOLDER6",,,,2)
			    If Len(aResult[nPosSldL]) > 0
			    	cNivBusc := cNivel
				    For nX := 1 To Len(aResult[nPosSldL])
		    			If oTree:TreeSeek(cNivBusc)
			    			cNivel := Soma1(cNivel,3)

			    			If aResult[nPosSldL][nX][4] <= 0
								cImg := "BR_VERMELHO"
						  	ElseIf aResult[nPosSldL][nX][3] $ c_ArmQld
						   		cImg := "BR_LARANJA"
						   	ElseIf (aResult[nPosSldL][nX][4]-aResult[nPosSldL][nX][5]-aResult[nPosSldL][nX][6]) > 0
							   	cImg := "BR_VERDE"
							Else
								cImg := "BR_AMARELO"
							EndIf
							
				    		oTree:AddItem("Armazem: "+aResult[nPosSldL][nX][3],cNivel,cImg,,,,2)
				    		If oTree:TreeSeek(cNivel)
					    		cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Produto: "+Alltrim(aResult[nPosSldL][nX][1])+" - "+aResult[nPosSldL][nX][2],cNivel, "",,,,2)
				    			If !Empty(aResult[nPosSldL][nX][8])
									cNivel := Soma1(cNivel,3)
					    			oTree:AddItem("Etiqueta. Origem: "+aResult[nPosSldL][nX][8],cNivel, "",,,,2)
							    EndIf

							    If Alltrim(aResult[nPosSldL][nX][11]) == "INVENT"
							    	cNivel := Soma1(cNivel,3)
					    			oTree:AddItem("Origem: INVENTARIO",cNivel, "",,,,2)
							    EndIf
							    If !Empty(aResult[nPosSldL][nX][12])
							    	cNivel := Soma1(cNivel,3)
					    			oTree:AddItem("Localiza็ใo: "+aResult[nPosSldL][nX][12],cNivel, "",,,,2)
							    EndIf

							    cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.Original: "+Alltrim(Transform(aResult[nPosSldL][nX][7],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			nQtdOri := aResult[nPosSldL][nX][7]
					    		cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Saldo: "+Alltrim(Transform(aResult[nPosSldL][nX][4],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Empenho: "+Alltrim(Transform(aResult[nPosSldL][nX][5],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Pr้-Empenho: "+Alltrim(Transform(aResult[nPosSldL][nX][6],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Disponivel: "+Alltrim(Transform(aResult[nPosSldL][nX][4]-aResult[nPosSldL][nX][5]-aResult[nPosSldL][nX][6]-aResult[nPosSldL][nX][13],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("A Distribuir: "+Alltrim(Transform(aResult[nPosSldL][nX][13],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    		EndIf
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						 cNivel := Soma1(cNivel,3)
						oTree:AddItem("Nใo hแ saldo por lote para esta etiqueta",cNivel, "",,,,2)
					EndIf
				Endif
			EndIf

		    If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
			    oTree:AddItem("Notas Fiscais de Entrada",cNivel,"FOLDER6",,,,2)
		    	If Len(aResult[nPosNFE]) > 0
			    	nQtdOri := 0
		    		cNivBusc := cNivel
		    		For nX := 1 To Len(aResult[nPosNFE])
			    		If oTree:TreeSeek(cNivBusc)
				    		cNivel := Soma1(cNivel,3)
				    		aAdd(aBusca,{cNivel,"SF1",aResult[nPosNFE][nX][10]})
				    		oTree:AddItem("Documento: "+aResult[nPosNFE][nX][3]+" - "+aResult[nPosNFE][nX][9],cNivel,"NOTE",,,,2)
				    		If oTree:TreeSeek(cNivel)
					    		cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Produto: "+Alltrim(aResult[nPosNFE][nX][1])+" - "+aResult[nPosNFE][nX][2],cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Dt.Digita็ใo: "+Dtoc(Stod(aResult[nPosNFE][nX][4])),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Proprietแrio: "+aResult[nPosNFE][nX][5]+" - "+aResult[nPosNFE][nX][6],cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.Original: "+Alltrim(Transform(aResult[nPosNFE][nX][7],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.AAbreu: "+Alltrim(Transform(aResult[nPosNFE][nX][8],"@E 999,999,999.9999")),cNivel, "",,,,2)
				 			   	cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("NCM Produto: "+Alltrim(Transform(aResult[nPosNFE][nX][14],PesqPict("SB1","B1_POSIPI"))),cNivel, "",,,,2)
				 			   	cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Estoque: "+Iif(aResult[nPosNFE][nX][15]$"S","Sim","Nใo"),cNivel, "",,,,2)
				    			nQtdOri += aResult[nPosNFE][nX][8]
				    		EndIf
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						cNivel := Soma1(cNivel,3)
						oTree:AddItem("Nใo hแ Nota Fiscal de Entrada para esta etiqueta",cNivel, "",,,,2)
					EndIf
				Endif
		    EndIf
		   	//If oTree:TreeSeek(cNivIni)
			//   cNivel := Soma1(cNivel,3)
			//    oTree:AddItem("Inspe็ใo de Entrada",cNivel,"FOLDER6",,,,2)
		   	//EndIf

			If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
			    oTree:AddItem("Empenhos",cNivel,"FOLDER6",,,,2)
		    	If Len(aResult[nPosEmp]) > 0
		    		cNivBusc := cNivel
		    		For nX := 1 To Len(aResult[nPosEmp])
			    		If oTree:TreeSeek(cNivBusc)
				    		cNivel := Soma1(cNivel,3)
				    		If aResult[nPosEmp][nX][8] == "P"
					    		cImg := "BR_AMARELO"
					    	ELSEIF aResult[nPosEmp][nX][8] == "D"
					    		cImg := "BR_PRETO"
				    		Else
					    		//cImg := Iif(aResult[nPosEmp][nX][6] > 0,"BR_VERDE","BR_VERMELHO")
					    		a_AreaSc2 := SC2->(GetArea())
					    		SC2->(DbGoto(aResult[nPosEmp][nX][10]))
					    		cImg := Iif(Alltrim(DtoS(SC2->C2_DATRF)) = '' , IIF (aResult[nPosEmp][nX][6] > 0, "BR_VERDE","BR_VERMELHO"),"BR_VERMELHO")
					    		RestArea(a_AreaSc2)
					    	EndIf
				    		nPerc := ((aResult[nPosEmp][nX][5] / nQtdOri) * 100)
				    		nPerc := Round(nPerc,2)
				    		IIF (aResult[nPosEmp][nX][8] <> "D", aAdd(aBusca,{cNivel,"SC2",aResult[nPosEmp][nX][10]}),aAdd(aBusca,{cNivel,"SZK",aResult[nPosEmp][nX][10]}))
				    		oTree:AddItem("Ordem de Produ็ใo: "+Alltrim(aResult[nPosEmp][nX][1])+" ("+Transform(nPerc,"@E 999.99")+"%)"+" - "+aResult[nPosEmp][nX][7],cNivel,cImg,,,,2)
				    		If oTree:TreeSeek(cNivel)
					    		cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Produto: "+Alltrim(aResult[nPosEmp][nX][2])+" - "+aResult[nPosEmp][nX][3],cNivel, "",,,,2)
								cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Armazem: "+aResult[nPosEmp][nX][4],cNivel, "",,,,2)
								cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Emissao: "+Dtoc(aResult[nPosEmp][nX][9]),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.Empenhada: "+Alltrim(Transform(aResult[nPosEmp][nX][5],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Saldo Empenhado: "+Alltrim(Transform(aResult[nPosEmp][nX][6],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    		EndIf
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						cNivel := Soma1(cNivel,3)
						oTree:AddItem("Etiqueta nใo programada em nenhuma Ordem de Produ็ใo",cNivel, "",,,,2)
					EndIf
				Endif
		    EndIf

			If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
				oTree:AddItem("Requisi็๕es para OPs",cNivel,"FOLDER6",,,,2)
		    	If Len(aResult[nPosReq]) > 0
		    		cNivBusc := cNivel
		    		For nX := 1 To Len(aResult[nPosReq])
			    		If oTree:TreeSeek(cNivBusc)
				    		cNivel := Soma1(cNivel,3)
				    		oTree:AddItem("Ordem de Produ็ใo: "+Alltrim(aResult[nPosReq][nX][1])+" - "+aResult[nPosReq][nX][6],cNivel,"NOTE",,,,2)
				    		If oTree:TreeSeek(cNivel)
					    		cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Produto: "+Alltrim(aResult[nPosReq][nX][2])+" - "+aResult[nPosReq][nX][3],cNivel, "",,,,2)
								cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Armazem: "+aResult[nPosReq][nX][4],cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.Empenhada: "+Alltrim(Transform(aResult[nPosReq][nX][5],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    		EndIf
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						cNivel := Soma1(cNivel,3)
						oTree:AddItem("Etiqueta nใo requisitada em nenhuma Ordem de Produ็ใo",cNivel, "",,,,2)
					EndIf
				Endif
		    EndIf

		    If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
			    oTree:AddItem("Apontamentos das OPs",cNivel,"FOLDER6",,,,2)
		    	If Len(aResult[nPosReq]) > 0
		    		cNivBusc := cNivel
		    		For nX := 1 To Len(aResult[nPosReq])
			    		If oTree:TreeSeek(cNivBusc)
				    		cNivel := Soma1(cNivel,3)
				    		oTree:AddItem("Ordem de Produ็ใo: "+Alltrim(aResult[nPosReq][nX][1])+" - "+aResult[nPosReq][nX][6],cNivel,"NOTE",,,,2)
				    		cNivOP := cNivel
				    		aAptos := aClone(aResult[nPosReq][nX][8])

				    		Asort( aAptos ,,, { | x,y | x[5] < y[5]} )

				    		For nW := 1 To Len(aAptos)
					    		If oTree:TreeSeek(cNivOP)
						    		cNivel := Soma1(cNivel,3)
						    		If aAptos[nW][6] <= 0
							    		cImg := "BR_VERMELHO"
						    		ElseIf aAptos[nW][3] $ c_ArmQld
						    			cImg := "BR_LARANJA"
						    	    ElseIf (aAptos[nW][6] - aAptos[nW][7]) > 0
							    		cImg := "BR_VERDE"
							    	Else
							    		cImg := "BR_AMARELO"
							    	EndIf
					    			oTree:AddItem("Fardo: "+aAptos[nW][5]+" - "+aAptos[nW][2],cNivel,cImg,,,,2)
					    			If oTree:TreeSeek(cNivel)
										cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Armazem: "+aAptos[nW][3],cNivel, "",,,,2)
						    			cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Qtd.Produzida PA: "+Alltrim(Transform(aAptos[nW][4],"@E 999,999,999.9999")),cNivel, "",,,,2)
										cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Saldo: "+Alltrim(Transform(aAptos[nW][6],"@E 999,999,999.9999")),cNivel, "",,,,2)
										cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Empenho: "+Alltrim(Transform(aAptos[nW][7],"@E 999,999,999.9999")),cNivel, "",,,,2)
						    			cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Qtd.Requisitada MP: "+Alltrim(Transform(aAptos[nW][8],"@E 999,999,999.9999")),cNivel, "",,,,2)
						    			cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Data Produ็ใo: "+Dtoc(Stod(aAptos[nW][13])),cNivel, "",,,,2)
						    			If !Empty(aAptos[nW][9])
											cNivel := Soma1(cNivel,3)
							    			oTree:AddItem("Empenhados OP: "+Alltrim(aAptos[nW][9]),cNivel, "",,,,2)
							    		EndIf
										If !Empty(aAptos[nW][10])
											cNivel := Soma1(cNivel,3)
							    			oTree:AddItem("Pedido Venda: "+Alltrim(aAptos[nW][10]),cNivel, "",,,,2)
							    		EndIf
						    			If !Empty(aAptos[nW][11])
											cNivel := Soma1(cNivel,3)
							    			oTree:AddItem("Pedido Liberado: "+Alltrim(aAptos[nW][11]),cNivel, "",,,,2)
							    		EndIf
							    		If !Empty(aAptos[nW][12])
											cNivel := Soma1(cNivel,3)
							    			oTree:AddItem("Nota Saida: "+Alltrim(aAptos[nW][12]),cNivel, "",,,,2)
							    		EndIf
						    		EndIf
					    		EndIf
					    	Next nW
							//ฺฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฟ
							//ณrafael ramos lavinas 20/09/2011. tratamento para amostraณ
							//ภฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤู
							//ฺฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฟ
							//ณarray                                            ณ
							//ณ[01] = "S/N" - Contem Dados [S/N]                ณ
							//ณ[02] = "Perda (Amostra/SBC) = "+Cod Prod.        ณ
							//ณ[03] = "Qtd.Perda (Amostra/SBC) = "+Quant.       ณ
							//ณ[04] = "Empenho (Amostra/SD4) = "+Cod Prod.      ณ
							//ณ[05] = "Qtd. Empenho (Amostra/SD4) = "+Quant.    ณ
							//ณ[06] = "Lote (Amostra/SB8) = "+Cod Prod+NumLote. ณ
							//ณ[07] = "Saldo Lote (Amostra/SB8) = "+Quant.      ณ
							//ณ[08] = "Lote da amostra"                         ณ
							//ณ[09] = Saldo do Lote.                            ณ
							//ภฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤู
							_adadamos := RetDadAmos(Alltrim(aResult[nPosReq][nX][1]),clotectl)
							if _adadamos[01] == "S"
					    		If oTree:TreeSeek(cNivOP)
						    		cNivel := Soma1(cNivel,3)
						    		If _adadamos[09] <= 0
							    		cImg := "BR_VERMELHO"
						    		else
							    		cImg := "BR_VERDE"
							    	EndIf
					    			oTree:AddItem("AMOSTRA: "+_adadamos[08],cNivel,cImg,,,,2)
					    			If oTree:TreeSeek(cNivel)
					    				if !empty(_adadamos[02])
											cNivel := Soma1(cNivel,3)
							    			oTree:AddItem(_adadamos[02],cNivel, "",,,,2)
							    		endif
							    		if !empty(_adadamos[03])
							    			cNivel := Soma1(cNivel,3)
							    			oTree:AddItem(_adadamos[03],cNivel, "",,,,2)
							    		endif
							    		if !empty(_adadamos[04])
											cNivel := Soma1(cNivel,3)
							    			oTree:AddItem(_adadamos[04],cNivel, "",,,,2)
									    endif
									    if !empty(_adadamos[05])
											cNivel := Soma1(cNivel,3)
							    			oTree:AddItem(_adadamos[05],cNivel, "",,,,2)
									    endif
									    if !empty(_adadamos[06])
							    			cNivel := Soma1(cNivel,3)
							    			oTree:AddItem(_adadamos[06],cNivel, "",,,,2)
							    		endif
							    		if !empty(_adadamos[07])
							    			cNivel := Soma1(cNivel,3)
							    			oTree:AddItem(_adadamos[07],cNivel, "",,,,2)
							    		endif
							    		if !empty(_adadamos[08])
							    			cNivel := Soma1(cNivel,3)
							    			oTree:AddItem(_adadamos[08],cNivel, "",,,,2)
							    		endif
						    		EndIf
					    		EndIf
					    	endif
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						cNivel := Soma1(cNivel,3)
						oTree:AddItem("Etiqueta nใo utilizada em nenhuma Ordem de Produ็ใo",cNivel, "",,,,2)
					EndIf
				Endif
		    EndIf

		    If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
				oTree:AddItem("Pedidos de Venda",cNivel,"FOLDER6",,,,2)
		    	If Len(aResult[nPosPV]) > 0
		    		cNivBusc := cNivel
		    		For nX := 1 To Len(aResult[nPosPV])
			    		If oTree:TreeSeek(cNivBusc)
				    		cNivel := Soma1(cNivel,3)
				    		aAdd(aBusca,{cNivel,"SC5",aResult[nPosPV][nX][11]})
				    		oTree:AddItem("Pedido: "+Alltrim(aResult[nPosPV][nX][3]),cNivel,"NOTE",,,,2)
				    		If oTree:TreeSeek(cNivel)
					    		cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Dt. Entrega: "+Dtoc(Stod(aResult[nPosPV][nX][4])),cNivel, "",,,,2)
								cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.Pedido: "+Alltrim(Transform(aResult[nPosPV][nX][6],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.Liberada: "+Alltrim(Transform(aResult[nPosPV][nX][7],"@E 999,999,999.9999")),cNivel, "",,,,2)
								cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Qtd.Faturada: "+Alltrim(Transform(aResult[nPosPV][nX][8],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("TES: "+aResult[nPosPV][nX][9]+" - "+aResult[nPosPV][nX][10],cNivel, "",,,,2)
				    		EndIf
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						cNivel := Soma1(cNivel,3)
						oTree:AddItem("Etiqueta nใo localizada em nenhum Pedido de Venda",cNivel, "",,,,2)
					EndIf
				Endif
		    EndIf

		    If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
				oTree:AddItem("Notas Fiscais de Saํda",cNivel,"FOLDER6",,,,2)
		    	If Len(aResult[nPosNFS]) > 0
		    		cNivBusc := cNivel
		    		For nX := 1 To Len(aResult[nPosNFS])
			    		If oTree:TreeSeek(cNivBusc)
				    		cNivel := Soma1(cNivel,3)
				    		aAdd(aBusca,{cNivel,"SF2",aResult[nPosNFS][nX][9]})
				    		oTree:AddItem("Documento: "+Alltrim(aResult[nPosNFS][nX][3]),cNivel,"NOTE",,,,2)
				    		If oTree:TreeSeek(cNivel)
					    		cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Emissใo: "+Dtoc(Stod(aResult[nPosNFS][nX][4])),cNivel, "",,,,2)
								cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("Quantidade: "+Alltrim(Transform(aResult[nPosNFS][nX][6],"@E 999,999,999.9999")),cNivel, "",,,,2)
				    			cNivel := Soma1(cNivel,3)
				    			oTree:AddItem("TES: "+aResult[nPosNFS][nX][7]+" - "+aResult[nPosNFS][nX][8],cNivel, "",,,,2)
				    		EndIf
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						cNivel := Soma1(cNivel,3)
						oTree:AddItem("Etiqueta nใo localizada em nenhuma Nota de Saida",cNivel, "",,,,2)
					EndIf
				Endif
		    EndIf
		    c_NvlCli	:= "0"
		    c_NvlPrd 	:= "0"
		    c_NvlOP		:= "0"
		    c_CodOP		:= ""	 
		    If oTree:TreeSeek(cNivIni)
				cNivel := Soma1(cNivel,3)
				oTree:AddItem("Saldos Importados P10",cNivel,"FOLDER6",,,,2)
		    	If Len(aResult[nPosP10][1]) > 0
		    		cNivBusc := cNivel
		    		For nX := 1 To Len(aResult[nPosP10][1])
			    		If oTree:TreeSeek(cNivBusc)
				    		cNivel := Soma1(cNivel,3)
				    		IIF ( Val(c_NvlCli) = 0, c_NvlCli:= cNivel,)
				    		oTree:AddItem("Cliente: "+Alltrim(aResult[nPosP10][1][nX][1]),cNivel,"FOLDER10",,,,2)
				    		For nY := 1 to Len(aResult[nPosP10][1][nX][2])
				    			cNivel := Soma1(cNivel,3)				    			
				    			oTree:TreeSeek(c_NvlCli)
				    			//IIF ( Val(c_NvlPrd) = 0, c_NvlPrd:= cNivel,)
				    			c_NvlPrd:= cNivel
				    			oTree:AddItem("Produto: "+Alltrim(aResult[nPosP10][1][nX][2][nY][1]),cNivel,"NOTE",,,,2)
				    			c_CodOP := ""
				    			For nW := 1 to Len(aResult[nPosP10][1][nX][2][nY][2])
				    				//cNivel := Soma1(cNivel,3)
				    				//oTree:TreeSeek(c_NvlPrd)
				    								    				
				    				If Alltrim(aResult[nPosP10][1][nX][2][nY][2][nW][1]) <> c_CodOP
				    					cNivel := Soma1(cNivel,3)
				    					oTree:TreeSeek(c_NvlPrd)
				    					oTree:AddItem("Ordem de Produ็ใo: "+Alltrim(aResult[nPosP10][1][nX][2][nY][2][nW][1]),cNivel,"NOTE",,,,2)
				    					c_CodOP := Alltrim(aResult[nPosP10][1][nX][2][nY][2][nW][1])
				    					c_NvlOP		:= cNivel
		    						EndIf
		    						cNivel := Soma1(cNivel,3)
				    				oTree:TreeSeek(c_NvlOP)
		    						c_Img := IIF (aResult[nPosP10][1][nX][2][nY][2][nW][5] > 0,"BR_VERDE","BR_VERMELHO")
		    						oTree:AddItem("Fardo: "+Alltrim(aResult[nPosP10][1][nX][2][nY][2][nW][2]),cNivel,c_Img,,,,2)
						    		If oTree:TreeSeek(cNivel)						    		
							    		cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Local: "+Alltrim(aResult[nPosP10][1][nX][2][nY][2][nW][3]),cNivel,"",,,,2)
										cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Quantidade Original: "+Alltrim(Transform(aResult[nPosP10][1][nX][2][nY][2][nW][4],"@E 999,999,999.9999")),cNivel, "",,,,2)
						    			cNivel := Soma1(cNivel,3)
						    			oTree:AddItem("Sado: "+Alltrim(Transform(aResult[nPosP10][1][nX][2][nY][2][nW][5],"@E 999,999,999.9999")),cNivel, "",,,,2)
						    		EndIf
						    	Next nW	
					    	Next nY	
						EndIf
					Next nX
				Else
					If oTree:TreeSeek(cNivel)
						cNivel := Soma1(cNivel,3)
						oTree:AddItem("Etiqueta nใo Importada do P10",cNivel, "",,,,2)
					EndIf
				Endif
		    EndIf
			
		    cNivel := Soma1(cNivel,3)

		    oTree:TreeSeek(cNivIni) // Retorna ao primeiro nํvel

		Next nZ

		oTree:TreeSeek(cPriNiv) // Retorna ao primeiro nํvel

	    oTree:bChange := {|| MudaBut(aBusca,oTree:GetCargo()) }

	    // Indica o t้rmino da contru็ใo da Tree
	    oTree:EndTree()

		oVisual := TButton():New(235,01,"Visualizar", oDlgLt,{|| MostraDoc(aBusca,oTree:GetCargo()) },40,015,,,.F.,.T.,.F.,,.F.,,,.F. )
		oVisual:lActive := .F.
		oImprim := TButton():New(235,42,"Imprimir", oDlgLt,{|| u_xRelRastro(aTLotes) },40,015,,,.F.,.T.,.F.,,.F.,,,.F. )
		oFecha  := TButton():New(235,84,"Sair", oDlgLt,{|| oDlgLt:End() },40,015,,,.F.,.T.,.F.,,.F.,,,.F. )

		ACTIVATE DIALOG oDlgLt CENTERED
	Else
		Aviso("Nใo Hแ Dados","Nใo Existe informa็๕es para os dados informados.",{"OK"})
	EndIf
EndIf

Return(aTLotes)

Static Function MudaBut(aBusca,cChave)

Local nPos  := aScan(aBusca,{|x| x[1] == cChave})

oVisual:lActive := (nPos > 0)

Return()

Static Function MostraDoc(aBusca,cChave)

Local nPos  := aScan(aBusca,{|x| x[1] == cChave})
Local aArea	:= GetArea()
Local aAux	:= {}

If nPos > 0 .And. aBusca[nPos][3] > 0
	If aBusca[nPos][2] == "SD5"
		aAux := SD5->(GetArea())
		SD5->(DbGoTo(aBusca[nPos][3]))
		A390Visual(aBusca[nPos][2],aBusca[nPos][3],2)
		RestArea(aAux)
	ElseIf aBusca[nPos][2] == "SF1"
		dbSelectArea("SF1")
		SF1->(dbSetOrder(1))
		SF1->(dbGoTo(aBusca[nPos][3]))
		A103NFiscal(aBusca[nPos][2],aBusca[nPos][3],2)
	ElseIf aBusca[nPos][2] == "SC2"
		aAux := SC2->(GetArea())
		SC2->(DbGoTo(aBusca[nPos][3]))
		A650View(aBusca[nPos][2],aBusca[nPos][3],2)
		RestArea(aAux)
	ElseIf aBusca[nPos][2] == "SC5"
		dbSelectArea("SC5")
		SC5->(dbSetOrder(1))
		SC5->(dbGoTo(aBusca[nPos][3]))
		A410Visual(aBusca[nPos][2],aBusca[nPos][3],2)
	ElseIf aBusca[nPos][2] == "SF2"
		dbSelectArea("SF2")
		SF2->(dbSetOrder(1))
		SF2->(dbGoTo(aBusca[nPos][3]))
		Mc090Visual(aBusca[nPos][2],aBusca[nPos][3],2)
	ElseIf aBusca[nPos][2] == "SZK"
		dbSelectArea("SZK")
		SZK->(dbSetOrder(1))
		SZK->(dbGoTo(aBusca[nPos][3]))
		AxVisual(aBusca[nPos][2],aBusca[nPos][3],2)
	EndIf
EndIf

RestArea(aArea)

Return()

Static Function VerMovLote(cLotePesq,cCliente,cPosicoes,aLotePad,cArmz)

Local aArea		:= GetArea()

Local cQuery 	:= ""
Local cQueryA	:= ""
Local cQueryB	:= ""
Local cAlias	:= CriaTrab(Nil,.F.)
Local c_Alias := GetNextAlias()
Local cProduto  := ""
Local aVet		:= {}
Local nX
Local nZ
Local cEnder
Local aLotes	:= {}
Local aIdentB6	:= {}
Local cDono
Local cNome
Local nRecF1
Local nRecC2
Local nRecF2
Local nRecC5
Local c_Desc
Local c_PrOPDesc
Local l_P1Q1 := .F.
Local c_NumOP := ""
Local a_DadosP10 	:= {}
Local n_PosP10 	:= 0
Local n_PosPrdP10	:= 0
Local c_Cliente	:= ""
Local c_Produto	:= ""
Local c_Tes		:= ""
Local n_Pos		:= 0
Local c_ArmQld	:= GetMv("MV_CQ")
Local l_AtuItPed	:= IsInCallStack("ATUITPED")

If !Empty(aLotePad)
	aLotes := aClone(aLotePad)
Else
	aLotes := IIF( !Empty(cLotePesq),{cLotePesq},{})
EndIf

For nX := 1 To Len(aLotes)

	cLotectl := aLotes[nX]
	aIdentB6 := {}

	// Vetor Principal
	// [01] Numero da Etiqueta
	// [02] Array com o saldo do lote
	// [03] Array com as notas de entrada
	// [04] Array com os enderecos do produto
	// [05] Array com os empenhos
	// [06] Array com as requisicoes e producoes
	// [07] Array com os pedidos de venda
	// [08] Array com as notas de saida
	// [09] Array com saldos importados
	aAdd(aVet,{cLotectl,{},{},{},{},{},{},{},{}})

    If "2" $ cPosicoes

		// [02] Filtra os saldos por lote
		cQueryA := "SELECT B8_PRODUTO,B8_LOTECTL,B8_NUMLOTE,B1_DESC,B8_LOCAL,B8_DOC,B8_ORIGLAN,SUM(B8_SALDO) NSALDO,SUM(B8_EMPENHO) NEMPENHO,SUM(B8_QTDORI) NQTDORI, SUM(B8_QACLASS) QTDDIST"
		cQueryA += " FROM "+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"
		cQueryA += " WHERE SB8.D_E_L_E_T_ = ' '"
		cQueryA += " AND SB1.D_E_L_E_T_ = ' '"
		cQueryA += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
		cQueryA += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
		cQueryA += " AND B8_PRODUTO = B1_COD"
		cQueryA += " AND B8_LOTECTL = '"+cLotectl+"'"
		cQueryA += " AND B8_ORIGLAN <> 'MI'"
		cQueryA += " AND SB8.B8_DOC <> 'IMPLAN' " 
		cQueryA += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
		cQueryA += " AND (
		//cQueryA += " 			CASE 	WHEN SB8.B8_ORIGLAN = 'NF' 
		//cQueryA += " 			THEN (	
		cQueryA += "					SELECT COUNT(*) FROM "+RetSqlName("SD1")+" SD1 
		cQueryA += " 					WHERE SD1.D_E_L_E_T_ = ' ' 
		cQueryA += " 					AND SD1.D1_FILIAL = '"+xFilial("SD1")+"' 
		cQueryA += " 					AND SD1.D1_COD = SB8.B8_PRODUTO
		cQueryA += " 					AND SD1.D1_LOTECTL = SB8.B8_LOTECTL
		cQueryA += " 					AND SD1.D1_NUMLOTE = SB8.B8_NUMLOTE
		cQueryA +=  					fRetSqlRec("SD1","SD1","AND ",a_RecsTbl)
		//cQueryA += " 				 )
		//cQueryA += " 			ELSE 1
		//cQueryA += " 			END
		cQueryA += " 			) > 0
		If cCliente <> Nil
			cQueryA += " AND B8_NUMLOTE = '"+cCliente+"'"
		EndIf
		If cArmz <> Nil .And. !Empty(cArmz)
			cQueryA += " AND B8_LOCAL = '"+cArmz+"'"
		EndIf
		cQueryA += " GROUP BY B8_PRODUTO,B8_LOTECTL,B8_NUMLOTE,B1_DESC,B8_LOCAL,B8_DOC, B8_ORIGLAN"
		cQueryA += " ORDER BY B8_LOCAL,B8_PRODUTO"

		//Filtra registro que foram liberados pela qualidade
		cQueryB := " SELECT B8_PRODUTO,B8_LOTECTL,B1_DESC,B8_LOCAL,B8_ORIGLAN,SUM(B8_SALDO) NSALDO,SUM(B8_EMPENHO) NEMPENHO,SUM(B8_QTDORI) NQTDORI, SUM(B8_QACLASS) QTDDIST"
		cQueryB += " FROM "+RetSQLName("SB1")+" SB1, "+RetSQLName("SB8")+" SB8 "
		cQueryB += " INNER JOIN "+RetSqlName("SD7")+" D7 		"
		cQueryB += " ON D7.D_E_L_E_T_ = ' '						"
		cQueryB += " AND D7_LOTECTL = B8_LOTECTL					"
		cQueryB += " AND D7_NUMLOTE = B8_NUMLOTE					"
		cQueryB += " AND D7_ESTORNO <> 'S'						"
		cQueryB +=  fRetSqlRec("SD7","SD7","AND ",a_RecsTbl)
		//cQueryB += " AND D7_LOCDEST = B8_LOCAL					"
		cQueryB += " AND D7_PRODUTO = B8_PRODUTO					"
		cQueryB += " WHERE SB8.D_E_L_E_T_ = ' '"
		cQueryB += " AND SB1.D_E_L_E_T_ = ' '"
		cQueryB += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
		cQueryB += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
		cQueryB += " AND B8_PRODUTO = B1_COD"
		cQueryB += " AND B8_LOTECTL = '"+cLotectl+"'"
		cQueryB +=  fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
		cQueryB += " GROUP BY B8_PRODUTO,B8_LOTECTL,B1_DESC,B8_LOCAL, B8_ORIGLAN"
		cQueryB += " ORDER BY B8_LOCAL,B8_PRODUTO"
		//Memowrite("c:\Queryb.txt",cQueryB)
		cQueryA := ChangeQuery(cQueryA)
		cQueryB := ChangeQuery(cQueryB)

		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQueryA),cAlias,.F.,.T.)

		While !(cAlias)->(EOF())
			If (cAlias)->B8_ORIGLAN = 'MI'
				(cAlias)->(DbSkip())
				Loop
			ENdIf
			cEtiqOri := (cAlias)->B8_LOTECTL
			cEnder := ""
			If (cAlias)->NSALDO > 0
				SBF->(DbSetOrder(2))
				If SBF->(DbSeek(xFilial("SBF")+(cAlias)->(B8_PRODUTO+B8_LOCAL+B8_LOTECTL+B8_NUMLOTE)))
					While SBF->(!EOF()) .And. SBF->(BF_FILIAL+BF_PRODUTO+BF_LOCAL+BF_LOTECTL+BF_NUMLOTE) == xFilial("SB")+(cAlias)->(B8_PRODUTO+B8_LOCAL+B8_LOTECTL+B8_NUMLOTE)
						If SBF->BF_QUANT > 0
							cEnder := SBF->BF_LOCALIZ
						EndIf
						SBF->(DbSkip())
					EndDo
				EndIf
			EndIf

			aAdd(aVet[nX][2],{(cAlias)->B8_PRODUTO,(cAlias)->B1_DESC,(cAlias)->B8_LOCAL,(cAlias)->NSALDO,(cAlias)->NEMPENHO,0,(cAlias)->NQTDORI,cEtiqOri,(cAlias)->B8_NUMLOTE,0,(cAlias)->B8_DOC,cEnder,(cAlias)->QTDDIST})
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQueryB),cAlias,.F.,.T.)

		While !(cAlias)->(EOF())

			cEtiqOri := (cAlias)->B8_LOTECTL
			cEnder := ""
			If (cAlias)->NSALDO > 0
				SBF->(DbSetOrder(2))
				If SBF->(DbSeek(xFilial("SBF")+(cAlias)->(B8_PRODUTO+B8_LOCAL+B8_LOTECTL)))
					While SBF->(!EOF()) .And. SBF->(BF_FILIAL+BF_PRODUTO+BF_LOCAL+BF_LOTECTL) == xFilial("SB")+(cAlias)->(B8_PRODUTO+B8_LOCAL+B8_LOTECTL)
						If SBF->BF_QUANT > 0
							cEnder := SBF->BF_LOCALIZ
						EndIf
						SBF->(DbSkip())
					EndDo
				EndIf
			EndIf

			aAdd(aVet[nX][2],{(cAlias)->B8_PRODUTO,(cAlias)->B1_DESC,(cAlias)->B8_LOCAL,(cAlias)->NSALDO,(cAlias)->NEMPENHO,0,(cAlias)->NQTDORI,cEtiqOri,"",0,"",cEnder,(cAlias)->QTDDIST})
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)


	EndIf

	If "3" $ cPosicoes

		// [03] Filtra as notas de entrada
		cQuery := "SELECT DISTINCT 	SD1.D1_COD,
		cQuery += " 				B1_DESC,
		cQuery += " 				SD1.D1_DOC,
		cQuery += " 				SD1.D1_SERIE,
		cQuery += " 				SD1.D1_DTDIGIT,
		cQuery += " 				SD1.D1_XXPROPR,
		cQuery += " 				SD1.D1_QUANT,
		cQuery += " 				SD1.D1_XXQTDRE,
		cQuery += " 				SD1.D1_IDENTB6,
		cQuery += " 				SD1.D1_FORNECE,
		cQuery += " 				SD1.D1_LOJA,
		cQuery += " 				SD1.D1_TIPO,
		cQuery += " 				SD1.D1_TES,
		cQuery += " 				SD1.D1_XXNCM,
		cQuery += " 				SD1.D1_XXATEST,
		cQuery += " 				SD1.D1_NUMLOTE,"
		cQuery += " 				SD1.D1_XXCOMPR"
		cQuery += " FROM "+RetSQLName("SB1")+" SB1, "+RetSQLName("SD1")+" SD1"
		//Rafael Nicolay - TecnoSum - 15/10/2013 - Inicio
		cQuery += " INNER JOIN "+RetSqlName("SF1")+" SF1 "
		cQuery += " ON SF1.D_E_L_E_T_ =  ' ' "
		cQuery += " AND SF1.F1_FILIAL = '"+xFilial("SF1")+"' "
		cQuery += " AND SF1.F1_DOC = SD1.D1_DOC"
		cQuery += " AND SF1.F1_SERIE = SD1.D1_SERIE"
		cQuery += " AND SF1.F1_FORNECE = SD1.D1_FORNECE"
		cQuery += " AND SF1.F1_STATUS <>  ' '"
		//Rafael Nicolay - TecnoSum - 15/10/2013 - Fim
		//Rafael Nicolay - DoiIt - 24/07/2014 - Inicio
		
		If l_AtuItPed
			/*
			cQuery += " INNER JOIN "+RetSqlName("SB6")+" SB6"
			cQuery += " ON SB6.D_E_L_E_T_ =  ' ' "	
			cQuery += " AND SB6.B6_FILIAL =  '"+xFilial("SB6")+"' "
			cQuery += " AND SB6.B6_IDENT  =  SD1.D1_IDENTB6 "
			cQuery += " AND SB6.B6_DOC    =  SD1.D1_DOC "
			cQuery += " AND SB6.B6_SERIE  =  SD1.D1_SERIE "
			cQuery += " AND SB6.B6_SALDO  > 0 "
			*/
			cQuery += " LEFT OUTER JOIN "+RetSqlName("SB6")+" SB6"	+CRLF
			cQuery += " ON SB6.D_E_L_E_T_ =  ' ' "	+CRLF
			cQuery += " AND SB6.B6_FILIAL =  '"+xFilial("SB6")+"' "	+CRLF
			cQuery += " AND SB6.B6_IDENT  =  SD1.D1_IDENTB6 "	+CRLF
			cQuery += " AND SB6.B6_DOC    =  SD1.D1_DOC "	+CRLF
			cQuery += " AND SB6.B6_SERIE  =  SD1.D1_SERIE "	+CRLF
			cQuery += " AND SB6.B6_SALDO  > 0 "	+CRLF
			cQuery += " LEFT OUTER JOIN "+RetSqlName("SD1")+" SD1_DEV"	+CRLF
			cQuery += " ON SD1_DEV.D_E_L_E_T_ =  ' ' "	+CRLF
			cQuery += " AND SD1_DEV.D1_FILIAL =  '"+xFilial("SD1")+"' "	+CRLF
			cQuery += " AND SD1_DEV.D1_FORNECE = '"+cCliente+"' "+CRLF
			cQuery += " AND SD1_DEV.D1_COD = SD1.D1_COD	"+CRLF
			cQuery += " AND SD1_DEV.D1_LOTECTL = SD1.D1_LOTECTL	"+CRLF
			cQuery += " AND SD1_DEV.D1_TIPO = 'D'	"+CRLF
			cQuery += fRetSqlRec("SD1","SD1_DEV","AND ",a_RecsTbl)
			cQuery += " AND COALESCE(SB6.R_E_C_N_O_,0) = 0		"+CRLF		
		EndIf	
		//Rafael Nicolay - DoiIt - 24/07/2014 - Fim
		cQuery += " WHERE SD1.D_E_L_E_T_ = ' '"
		cQuery += " AND SB1.D_E_L_E_T_ = ' '"
		cQuery += " AND SD1.D1_FILIAL = '"+xFilial("SD1")+"'"
		cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
		cQuery += " AND SD1.D1_COD = B1_COD"
		cQuery += " AND SD1.D1_LOTECTL = '"+cLotectl+"' "
		cQuery += fRetSqlRec("SD1","SD1","AND ",a_RecsTbl)
		If cCliente <> Nil
			//cQuery += " AND D1_NUMLOTE = '"+cCliente+"' "
			cQuery += " AND SD1.D1_XXPROPR = '"+cCliente+"' "
		EndIf
		If cArmz <> Nil .And. !Empty(cArmz)
			cQuery += " AND SD1.D1_LOCAL = '"+cArmz+"'"
		EndIf
		If l_AtuItPed
			cQuery += " AND (COALESCE(SB6.R_E_C_N_O_,0) > 0 OR COALESCE(SD1_DEV.R_E_C_N_O_,0) > 0)
			cQuery += " AND SF1.F1_TIPO = 'B'
		EndIf
		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

		SA1->(DbSetOrder(1))
		SA2->(DbSetOrder(1))
		SF1->(DbSetOrder(1))
		While !(cAlias)->(EOF())
			nRecF1 := 0
			If SF1->(DbSeek(xFilial("SF1")+(cAlias)->(D1_DOC+D1_SERIE+D1_FORNECE+D1_LOJA+D1_TIPO)))
				nRecF1 := SF1->(Recno())
			EndIf
			cDono := ""
			cPropri := ""
			If SA1->(DbSeek(xFilial("SA1")+(cAlias)->D1_XXPROPR))
				cPropri := SA1->A1_NREDUZ
				cDono := SA1->A1_NREDUZ
			EndIf

			cNome := ""
			If (cAlias)->D1_TIPO $ "B|D"
				If SA1->(DbSeek(xFilial("SA1")+(cAlias)->(D1_FORNECE+D1_LOJA)))
					cNome := SA1->A1_NREDUZ
				EndIf
			Else
				If SA2->(DbSeek(xFilial("SA2")+(cAlias)->(D1_FORNECE+D1_LOJA)))
					cNome := SA2->A2_NREDUZ
				EndIf
			EndIf
			
			c_Tes := (cAlias)->D1_TES
			aAdd(aVet[nX][3],{(cAlias)->D1_COD,(cAlias)->B1_DESC,(cAlias)->D1_DOC,(cAlias)->D1_DTDIGIT,(cAlias)->D1_XXPROPR,cDono,(cAlias)->D1_QUANT,(cAlias)->D1_XXQTDRE,cNome,nRecF1,(cAlias)->D1_SERIE,cPropri,c_Tes,(cAlias)->D1_XXNCM,(cAlias)->D1_XXATEST,(cAlias)->D1_XXCOMPR})
			If !Empty((cAlias)->D1_IDENTB6)
				aAdd(aIdentB6,(cAlias)->D1_IDENTB6)
			EndIf
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

	EndIf

	If "4" $ cPosicoes

		// [04] Filtra os enderecos
		For nZ := 1 To Len(aVet[nX][2])
			aEnderec := RetEndereco(aVet[nX][2][nZ][1],aVet[nX][2][nZ][3],cLoteCtl,aVet[nX][2][nZ][9],cArmz)
			If Len(aEnderec) > 0
				aAdd(aVet[nX][4],aClone(aEnderec))
			EndIf
		Next nZ

	EndIf

	If "5" $ cPosicoes

		// [05] Filtra os pre - empenhos
		cQuery := "SELECT ZF_OP,ZF_COD,B1_DESC,ZF_LOCAL,SUM(ZF_SALDO) NSALDO"+CRLF
		cQuery += " FROM "+RetSQLName("SZF")+" SZF,"+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"+CRLF
		cQuery += " WHERE SZF.D_E_L_E_T_ = ' '"+CRLF
		cQuery += " AND SB8.D_E_L_E_T_ = ' '"+CRLF
		cQuery += " AND SB1.D_E_L_E_T_ = ' '"+CRLF
		cQuery += " AND ZF_FILIAL = '"+xFilial("SZF")+"'"+CRLF
		cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"+CRLF
		cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"+CRLF
		cQuery += " AND ZF_COD = B1_COD"+CRLF
		cQuery += " AND ZF_COD = B8_PRODUTO"+CRLF
		cQuery += " AND ZF_LOCAL = B8_LOCAL"+CRLF
		cQuery += " AND ZF_LOTECTL = B8_LOTECTL"+CRLF
		cQuery += " AND ZF_NUMLOTE = B8_NUMLOTE"+CRLF
		cQuery += " AND B8_LOTECTL = '"+cLotectl+"'"+CRLF
		If cCliente <> Nil
			cQuery += " AND B8_NUMLOTE = '"+cCliente+"'"+CRLF
		EndIf
		If cArmz <> Nil .And. !Empty(cArmz)
			cQuery += " AND B8_LOCAL = '"+cArmz+"'"+CRLF
		EndIf
		cQuery += " AND B8_SALDO > 0	"
		cQuery += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
		cQuery += " GROUP BY ZF_OP,ZF_COD,B1_DESC,ZF_LOCAL "+CRLF
		cQuery += " ORDER BY ZF_OP,ZF_LOCAL,ZF_COD"+CRLF

		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

		SC2->(DbSetOrder(1))
		SB1->(DbSetOrder(1))
		While !(cAlias)->(EOF())
			cProduto := ""
			nRecC2   := 0
			If SC2->(DbSeek(xFilial("SC2")+(cAlias)->ZF_OP)) .And. SB1->(DbSeek(xFilial("SB1")+SC2->C2_PRODUTO))
				cProduto := SB1->B1_DESC
				nRecC2   := SC2->(Recno())
			EndIf
			aAdd(aVet[nX][5],{(cAlias)->ZF_OP,(cAlias)->ZF_COD,(cAlias)->B1_DESC,(cAlias)->ZF_LOCAL,(cAlias)->NSALDO,(cAlias)->NSALDO,cProduto,"P",SC2->C2_EMISSAO,nRecC2 })
			nPosB8 := aScan(aVet[nX][2],{|x| x[1]==(cAlias)->ZF_COD .And. x[3]==(cAlias)->ZF_LOCAL})
			If nPosB8 > 0
				aVet[nX][2][nPosB8][6] += NSALDO
			EndIf
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

		// [05] Filtra os empenhos
		cQuery := "SELECT D4_OP,D4_COD,B1_DESC,D4_LOCAL,SUM(D4_QTDEORI) NQUANT,SUM(D4_QUANT) NSALDO "
		//cQuery := "SELECT D4_OP,D4_COD,B1_DESC,D4_LOCAL,SUM(B8_SALDO) NQUANT,SUM(B8_EMPENHO) NSALDO "
		cQuery += " FROM "+RetSQLName("SD4")+" SD4,"+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"
		cQuery += " WHERE SD4.D_E_L_E_T_ = ' '"
		cQuery += " AND SB8.D_E_L_E_T_ = ' '"
		cQuery += " AND SB1.D_E_L_E_T_ = ' '"
		cQuery += " AND D4_FILIAL = '"+xFilial("SD4")+"'"
		cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
		cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
		cQuery += " AND D4_COD = B1_COD"
		cQuery += " AND D4_COD = B8_PRODUTO" //
		cQuery += " AND D4_LOCAL = B8_LOCAL" //
		cQuery += " AND D4_LOTECTL = B8_LOTECTL"
		cQuery += " AND D4_NUMLOTE = B8_NUMLOTE"//
		cQuery += fRetSqlRec("SD4","SD4","AND ",a_RecsTbl)
		cQuery += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
		cQuery += " AND B8_LOTECTL = '"+cLotectl+"'"
		If cCliente <> Nil
			cQuery += " AND B8_NUMLOTE = '"+cCliente+"'"
		EndIf
		//cQuery += " AND B8_SALDO > 0	"
		If cArmz <> Nil .And. !Empty(cArmz)
			cQuery += " AND B8_LOCAL = '"+cArmz+"'"
		EndIf
		cQuery += " GROUP BY D4_OP,D4_COD,B1_DESC,D4_LOCAL"
		cQuery += " ORDER BY D4_OP,D4_LOCAL,D4_COD"

		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

		SC2->(DbSetOrder(1))
		SB1->(DbSetOrder(1))
		While !(cAlias)->(EOF())
			cProduto := ""
			nRecC2	 := 0
			If SC2->(DbSeek(xFilial("SC2")+(cAlias)->D4_OP)) .And. SB1->(DbSeek(xFilial("SB1")+SC2->C2_PRODUTO))
				cProduto := SB1->B1_DESC
				nRecC2   := SC2->(Recno())
			EndIf
			aAdd(aVet[nX][5],{(cAlias)->D4_OP,(cAlias)->D4_COD,(cAlias)->B1_DESC,(cAlias)->D4_LOCAL,(cAlias)->NQUANT,(cAlias)->NSALDO,cProduto,"E",SC2->C2_EMISSAO,nRecC2 })
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)
		//Tratamento para aparecer as OPS que foram Excluidas pela rotina de Apontamento de Produ็ใo
		cQuery := " Select R_E_C_N_O_ RECSZK, SZK.* From "+RetSqlName("SZK")+" SZK	"+CRLF
		cQuery += " Where SZK.D_E_L_E_T_ = ' '					"+CRLF
		cQuery += " And ZK_FILIAL = '"+xFilial("SZK")+"'		"+CRLF
		cQuery += " And ZK_LOTECTL = '"+cLotectl+"'			"+CRLF
		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)
		While !(cAlias)->(EOF())
			c_Desc 	:= Alltrim(Posicione("SB1",1,xFilial("SB1")+(cAlias)->ZK_PRODEXC,"B1_DESC"))
			c_PrOPDesc	:= Alltrim(Posicione("SB1",1,xFilial("SB1")+(cAlias)->ZK_PRODEXC,"B1_DESC"))

			aAdd(aVet[nX][5],{(cAlias)->ZK_OPEXCLU,(cAlias)->ZK_PRODEXC,c_Desc,(cAlias)->ZK_LOCALEX,(cAlias)->ZK_QTDEEXC,(cAlias)->ZK_QUANTOR,c_PrOPDesc,"D",Stod((cAlias)->ZK_DATAEXC),(cAlias)->RECSZK })
			(cAlias)->(DbSkip())
		EndDo
		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)
		Asort( aVet[nX][5] ,,, { | x,y | x[1] < y[1]} )

	EndIf

	If "6" $ cPosicoes

		// [06] Filtra as requisicoes
		/*
		cQuery := "SELECT D3_OP,D3_COD,B1_DESC,D3_LOCAL,D3_QUANT NQUANT,D3_NUMSEQ,D3_LOTECTL"+CRLF
		cQuery += " 		 ,(SELECT D3OP.D3_OP 											"+CRLF
		cQuery += " 		 	FROM SD3010 SD31											"+CRLF
		cQuery += " 				INNER JOIN												"+CRLF
		cQuery += " 					(SELECT SD311.D3_OP, D3.D3_NUMSEQ					"+CRLF
		cQuery += " 						FROM "+RetSqlName("SD3")+" SD311				"+CRLF
		cQuery += "             		    INNER JOIN "+RetSqlName("SD3")+" D3				"+CRLF
		cQuery += "                  		ON D3.D_E_L_E_T_ = ''							"+CRLF
		cQuery += " 						AND D3.D3_FILIAL = '"+xFilial("SD3")+"'			"+CRLF
		cQuery += " 						AND D3.D3_NUMLOTE = SD311.D3_NUMLOTE			"+CRLF
		cQuery += " 						AND D3.D3_LOTECTL = SD311.D3_LOTECTL			"+CRLF
		cQuery += " 						AND D3.D3_LOCAL = '"+GetMv("MV_CQ")+"'			"+CRLF
		cQuery += " 						AND D3.D3_OP = ''								"+CRLF
		cQuery += " 						AND D3.D3_ESTORNO = SD311.D3_ESTORNO			"+CRLF
		cQuery += " 						WHERE SD311.D3_OP <> ''							"+CRLF
		cQuery += " 						AND SD311.D_E_L_E_T_ = ''						"+CRLF
		cQuery += " 						AND SD311.D3_LOCAL = '"+GetMv("MV_CQ")+"'		"+CRLF
		cQuery += " 						AND SD311.D3_FILIAL = '"+xFilial("SD3")+"'		"+CRLF
		cQuery += " 						AND SD311.D3_LOTECTL = '"+cLotectl+"'			"+CRLF
		cQuery += " 						AND SD311.D3_ESTORNO <> 'S') D3OP				"+CRLF
		cQuery += " 				ON D3OP.D3_NUMSEQ = SD31.D3_NUMSEQ						"+CRLF
		cQuery += " 				WHERE SD31.D_E_L_E_T_ = ''								"+CRLF
		cQuery += " 				AND SD31.D3_FILIAL = '"+xFilial("SD3")+"'				"+CRLF
		cQuery += " 				AND SD31.D3_OP = ''										"+CRLF
		cQuery += "					AND SD31.D3_LOCAL <> '"+GetMv("MV_CQ")+"'				"+CRLF
		cQuery += " 				AND SD31.D3_ESTORNO <> 'S'								"+CRLF
		cQuery += " 				AND SD31.D3_NUMSEQ = SD3.D3_NUMSEQ						"+CRLF
		cQuery += " 				AND SD3.D3_OP  = ' '									"+CRLF
		cQuery += " 				AND SD3.D3_LOCAL <> '"+GetMv("MV_CQ")+"') AS NUMOP		"+CRLF
		cQuery += " FROM "+RetSQLName("SD3")+" SD3,"+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"+CRLF
		cQuery += " WHERE SD3.D_E_L_E_T_ = ''"+CRLF
		cQuery += " AND SB8.D_E_L_E_T_ = ''"+CRLF
		cQuery += " AND SB1.D_E_L_E_T_ = ''"+CRLF
		cQuery += " AND D3_FILIAL = '"+xFilial("SD3")+"'"+CRLF
		cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"+CRLF
		cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"+CRLF
		cQuery += " AND D3_COD = B1_COD"+CRLF
		cQuery += " AND D3_COD = B8_PRODUTO"+CRLF
		cQuery += " AND D3_LOCAL = B8_LOCAL"+CRLF
		cQuery += " AND D3_LOTECTL = B8_LOTECTL"+CRLF
		cQuery += " AND D3_NUMLOTE = B8_NUMLOTE"+CRLF
		cQuery += " AND B8_LOTECTL = '"+cLotectl+"'"+CRLF
//		If cCliente <> Nil
//			cQuery += " AND B8_NUMLOTE = '"+cCliente+"'"+CRLF
//		EndIf
		If cArmz <> Nil .And. !Empty(cArmz)
			cQuery += " AND B8_LOCAL = '"+cArmz+"'"+CRLF
		EndIf
		cQuery += " AND D3_ESTORNO <> 'S'"+CRLF
		cQuery += " AND D3_CF IN ('PR0','DE4')"+CRLF
		cQuery += " ORDER BY D3_OP,D3_LOCAL,D3_COD"+CRLF
		*/
		cQuery := "SELECT CASE WHEN TRIM(D3_OP) <>  ' ' THEN 'F'||D3_OP					"+CRLF
		cQuery += " 		ELSE														"+CRLF
		cQuery += " 		'T'||(SELECT D3OP.D3_OP										"+CRLF
		cQuery += " 		 	FROM "+RetSqlName("SD3")+" SD31							"+CRLF
		cQuery += " 			INNER JOIN												"+CRLF
		cQuery += " 					(SELECT SD311.D3_OP, D3.D3_NUMSEQ				"+CRLF
		cQuery += " 					FROM "+RetSqlName("SD3")+" SD311				"+CRLF
		cQuery += "             	    INNER JOIN "+RetSqlName("SD3")+" D3				"+CRLF
		cQuery += "                		ON D3.D_E_L_E_T_ = ''							"+CRLF
		cQuery += " 					AND D3.D3_FILIAL = '"+xFilial("SD3")+"'			"+CRLF
		cQuery += " 					AND D3.D3_NUMLOTE = SD311.D3_NUMLOTE			"+CRLF
		cQuery += " 					AND D3.D3_LOTECTL = SD311.D3_LOTECTL			"+CRLF
		cQuery += " 					AND D3.D3_LOCAL = '"+c_ArmQld+"'				"+CRLF
		cQuery += " 					AND D3.D3_OP = ''								"+CRLF
		cQuery += " 					AND D3.D3_ESTORNO = SD311.D3_ESTORNO			"+CRLF
		cQuery += " 					WHERE SD311.D3_OP <> ''							"+CRLF
		cQuery += " 					AND SD311.D_E_L_E_T_ = ''						"+CRLF
		cQuery += " 					AND SD311.D3_LOCAL = '"+c_ArmQld+"'				"+CRLF
		cQuery += " 					AND SD311.D3_FILIAL = '"+xFilial("SD3")+"'		"+CRLF
		cQuery += " 					AND SD311.D3_LOTECTL = '"+cLotectl+"'			"+CRLF
		cQuery += 						fRetSqlRec("SD3","SD311","AND ",a_RecsTbl)
		cQuery += " 					AND SD311.D3_ESTORNO <> 'S') D3OP				"+CRLF
		cQuery += " 			ON D3OP.D3_NUMSEQ = SD31.D3_NUMSEQ						"+CRLF
		cQuery += " 				WHERE SD31.D_E_L_E_T_ = ''							"+CRLF
		cQuery += " 				AND SD31.D3_FILIAL = '"+xFilial("SD3")+"'			"+CRLF
		cQuery += " 				AND SD31.D3_OP = ''									"+CRLF
		cQuery += "					AND SD31.D3_LOCAL <> '"+c_ArmQld+"'					"+CRLF
		cQuery += " 				AND SD31.D3_ESTORNO <> 'S'							"+CRLF
		cQuery += " 				AND SD31.D3_NUMSEQ = SD3.D3_NUMSEQ					"+CRLF
		cQuery += " 				AND SD3.D3_OP  = ' '								"+CRLF
		cQuery += 					fRetSqlRec("SD3","SD31","AND ",a_RecsTbl)
		cQuery += " 				AND SD3.D3_LOCAL <> '"+c_ArmQld+"') END  D3_OP		"+CRLF 
		cQuery += "			,D3_COD														"+CRLF
		cQuery += "			,B1_DESC													"+CRLF
		cQuery += "			,D3_LOCAL													"+CRLF
		cQuery += "			,D3_QUANT NQUANT											"+CRLF
		cQuery += "			,D3_NUMSEQ													"+CRLF
		cQuery += "			,D3_LOTECTL													"+CRLF							
		cQuery += " FROM "+RetSQLName("SD3")+" SD3,"+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"+CRLF
		cQuery += " WHERE SD3.D_E_L_E_T_ = ''"+CRLF
		cQuery += " AND SB8.D_E_L_E_T_ = ''"+CRLF
		cQuery += " AND SB1.D_E_L_E_T_ = ''"+CRLF
		cQuery += " AND D3_FILIAL = '"+xFilial("SD3")+"'"+CRLF
		cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"+CRLF
		cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"+CRLF
		cQuery += " AND D3_COD = B1_COD"+CRLF
		cQuery += " AND D3_COD = B8_PRODUTO"+CRLF
		cQuery += " AND D3_LOCAL = B8_LOCAL"+CRLF
		cQuery += " AND D3_LOTECTL = B8_LOTECTL"+CRLF
		cQuery += " AND D3_NUMLOTE = B8_NUMLOTE"+CRLF
		cQuery += fRetSqlRec("SD3","SD3","AND ",a_RecsTbl)
		cQuery += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
		cQuery += " AND B8_LOTECTL = '"+cLotectl+"'"+CRLF
		If cArmz <> Nil .And. !Empty(cArmz)
			cQuery += " AND B8_LOCAL = '"+cArmz+"'"+CRLF
		EndIf
		cQuery += " AND D3_ESTORNO <> 'S'"+CRLF
		cQuery += " AND D3_CF IN ('PR0','DE4')"+CRLF
		cQuery += " ORDER BY D3_OP,D3_LOCAL,D3_COD"+CRLF
//		MemoWrite("c:\Query_Apto.txt",cQuery)
		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

		SC2->(DbSetOrder(1))
		SB1->(DbSetOrder(1))
		While !(cAlias)->(EOF())
			//l_P1Q1 	:= 	IIF(!Empty(Alltrim((cAlias)->D3_OP)),.F.,.T.)			
//			c_NumOP :=  IIF(!Empty(Alltrim((cAlias)->D3_OP)), (cAlias)->D3_OP, IIF(!Empty(Alltrim((cAlias)->NUMOP)),(cAlias)->NUMOP,""))
			l_P1Q1 	:= 	IIF(Substr((cAlias)->D3_OP,1,1) = 'T',.T.,.F.)
			c_NumOP :=	Substr((cAlias)->D3_OP,2)
			If Empty(Alltrim(c_NumOp))
				(cAlias)->(DbSkip())
				Loop
			EndIf
			nPos := aScan(aVet[nX][6],{|x| x[1] == c_NumOP .And. x[2] == (cAlias)->D3_COD .And. x[4] == (cAlias)->D3_LOCAL})
			If nPos == 0
				cProduto := ""
				If SC2->(DbSeek(xFilial("SC2")+c_NumOP)) .And. SB1->(DbSeek(xFilial("SB1")+SC2->C2_PRODUTO))
					cProduto := SB1->B1_DESC
				EndIf
				aAdd(aVet[nX][6],{c_NumOP,(cAlias)->D3_COD,AllTrim((cAlias)->B1_DESC),(cAlias)->D3_LOCAL,(cAlias)->NQUANT,cProduto,{{(cAlias)->D3_NUMSEQ,(cAlias)->NQUANT,l_P1Q1}},{} })
			Else
				aVet[nX][6][nPos][5] += (cAlias)->NQUANT
				nPosNumSeq := aScan(aVet[nX][6][nPos][7],{|x| x[1] == (cAlias)->D3_NUMSEQ})
				If (nPosNumSeq == 0)
					aAdd(aVet[nX][6][nPos][7],{(cAlias)->D3_NUMSEQ,(cAlias)->NQUANT,l_P1Q1})
				EndIf
			EndIf
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

		If Len(aVet[nX][6]) > 0
			For nZ := 1 To Len(aVet[nX][6])
				aProducao := AptoOP(aVet[nX][6][nZ][1],aVet[nX][6][nZ][7],aVet[nX][1],aVet[nX][6][nZ][4])
				aVet[nX][6][nZ][8] := aClone(aProducao)
			Next nZ
		EndIf

	EndIf

	If "7" $ cPosicoes

		// [07] Filtra os pedidos de venda
		If Len(aIdentB6) > 0
			cQuery := "SELECT C6_PRODUTO,B1_DESC,C6_NUM,C6_ENTREG,C6_CLI,C6_LOJA,C6_QTDVEN,C6_QTDEMP,C6_QTDENT,C6_TES,F4_FINALID"
			cQuery += " FROM "+RetSQLName("SC6")+" SC6,"+RetSQLName("SB1")+" SB1,"+RetSQLName("SF4")+" SF4"
			cQuery += " WHERE SC6.D_E_L_E_T_ = ''"
			cQuery += " AND SB1.D_E_L_E_T_ = ''"
			cQuery += " AND SF4.D_E_L_E_T_ = ''"
			cQuery += " AND C6_FILIAL = '"+xFilial("SD2")+"'"
			cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
			cQuery += " AND F4_FILIAL = '"+xFilial("SF4")+"'"
			cQuery += " AND C6_PRODUTO = B1_COD"
			cQuery += " AND C6_TES = F4_CODIGO"
			cQuery += " AND C6_IDENTB6 IN"
			cQuery += " ("
			For nZ := 1 To Len(aIdentB6)
				cQuery += "'"+aIdentB6[nZ]+"'"
				If nZ <> Len(aIdentB6)
					cQuery += ","
				EndIf
			Next nZ
			cQuery += ")"
			cQuery += " ORDER BY C6_NUM"
		Else
			cQuery := "SELECT C6_PRODUTO,B1_DESC,C6_NUM,C6_ENTREG,C6_CLI,C6_LOJA,C6_QTDVEN,C6_QTDEMP,C6_QTDENT,C6_TES,F4_FINALID"
			cQuery += " FROM "+RetSQLName("SC6")+" SC6,"+RetSQLName("SB1")+" SB1,"+RetSQLName("SF4")+" SF4"
			cQuery += " WHERE SC6.D_E_L_E_T_ = ''"
			cQuery += " AND SB1.D_E_L_E_T_ = ''"
			cQuery += " AND SF4.D_E_L_E_T_ = ''"
			cQuery += " AND C6_FILIAL = '"+xFilial("SD2")+"'"
			cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
			cQuery += " AND F4_FILIAL = '"+xFilial("SF4")+"'"
			cQuery += " AND C6_PRODUTO = B1_COD"
			cQuery += " AND C6_TES = F4_CODIGO"
			cQuery += " AND C6_LOTECTL = '"+cLotectl+"'"
			If cCliente <> Nil
				cQuery += " AND C6_NUMLOTE = '"+cCliente+"'"
			EndIf
			cQuery += " ORDER BY C6_NUM"
		EndIf

		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

		While !(cAlias)->(EOF())
			nRecC5 := 0
			If SC5->(DbSeek(xFilial("SC5")+(cAlias)->C6_NUM))
				nRecC5 := SC5->(Recno())
			EndIf
			n_Pos	:= aScan(aVet[nX][7],{|x|x[11] = nRecC5})
			If n_Pos > 0
				aVet[nX][7][n_Pos][6] += (cAlias)->C6_QTDVEN
				aVet[nX][7][n_Pos][7] += (cAlias)->C6_QTDEMP
				aVet[nX][7][n_Pos][8] += (cAlias)->C6_QTDENT
			Else
				aAdd(aVet[nX][7],{	(cAlias)->C6_PRODUTO,;
									(cAlias)->B1_DESC,;
									(cAlias)->C6_NUM,;
									(cAlias)->C6_ENTREG,;
									(cAlias)->C6_CLI,;
									(cAlias)->C6_QTDVEN,;
									(cAlias)->C6_QTDEMP,;
									(cAlias)->C6_QTDENT,;
									(cAlias)->C6_TES,;
									(cAlias)->F4_FINALID,;
									nRecC5})
			EndIf						
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

	EndIf

	If "8" $ cPosicoes

		// [08] Filtra as notas de saida

		cQuery := "SELECT D2_COD,B1_DESC,D2_DOC,D2_SERIE,D2_EMISSAO,D2_CLIENTE,D2_LOJA,D2_QUANT,D2_TES,F4_FINALID"
		cQuery += " FROM "+RetSQLName("SD2")+" SD2,"+RetSQLName("SB1")+" SB1,"+RetSQLName("SF4")+" SF4,"+RetSQLName("SD1")+" SD1"
		cQuery += " WHERE SD2.D_E_L_E_T_ = ''"
		cQuery += " AND SB1.D_E_L_E_T_ = ''"
		cQuery += " AND SF4.D_E_L_E_T_ = ''"
		cQuery += " AND SD1.D_E_L_E_T_ = ''"
		cQuery += " AND D2_FILIAL  = '"+xFilial("SD2")+"'"
		cQuery += " AND B1_FILIAL  = '"+xFilial("SB1")+"'"
		cQuery += " AND F4_FILIAL  = '"+xFilial("SF4")+"'"
		cQuery += " AND D1_FILIAL  = '"+xFilial("SD1")+"'"
		cQuery += " AND D2_COD     = B1_COD"
		cQuery += " AND D2_TES     = F4_CODIGO"
		
		If cArmE1 <> Nil .And. !Empty(cArmE1)
			cQuery += " AND D2_LOCAL = 'E1'"
			cQuery += " AND D2_LOTECTL = '"+cLotectl+"'"
		else
			cQuery += " AND D1_DOC     = D2_NFORI"
			cQuery += " AND D1_SERIE   = D2_SERIORI"
			cQuery += " AND D1_ITEM    = D2_ITEMORI"			
		EndIf
		cQuery += fRetSqlRec("SD1","SD1","AND ",a_RecsTbl)
		cQuery += fRetSqlRec("SD2","SD2","AND ",a_RecsTbl)
		cQuery += " AND D1_LOTECTL = '"+cLotectl+"'"
		cQuery += " ORDER BY D2_EMISSAO,D2_DOC"

		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

		SF2->(DbSetOrder(2))
		While !(cAlias)->(EOF())
			nRecF2 := 0
			If SF2->(DbSeek(xFilial("SF2")+(cAlias)->(D2_CLIENTE+D2_LOJA+D2_DOC+D2_SERIE)))
				nRecF2 := SF2->(Recno())
			EndIf
			n_Pos	:= aScan(aVet[nX][8],{|x|x[9] = nRecF2})
			If n_Pos > 0
				aVet[nX][8][n_Pos][6] += (cAlias)->D2_QUANT
			Else
				aAdd(aVet[nX][8],{	(cAlias)->D2_COD,;
									(cAlias)->B1_DESC,;
									(cAlias)->D2_DOC,;
									(cAlias)->D2_EMISSAO,;
									(cAlias)->D2_CLIENTE,;
									(cAlias)->D2_QUANT,;
									(cAlias)->D2_TES,;
									(cAlias)->F4_FINALID,;
									nRecF2,;
									(cAlias)->D2_SERIE})
			EndIf						
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

	EndIf
	If "9" $ cPosicoes
	
		cQuery := " SELECT 	DISTINCT
		cQuery += " 			SZN.ZN_LOCAL,
		cQuery += " 			SZN.ZN_CLIENTE,
		cQuery += " 			SA1.A1_NREDUZ,
		cQuery += " 			SB8.B8_PRODUTO,
		cQuery += " 			SB1.B1_DESC,
		cQuery += " 			SB8.B8_QTDORI,
		cQuery += " 			SB8.B8_SALDO,
		cQuery += " 			SZN.ZN_OP,
		cQuery += " 			SB8.B8_XXIDENT,
		cQuery += " 			SB8.B8_LOTECTL,
		cQuery += " 			SB8.B8_NUMLOTE,
		cQuery += " 			COALESCE(SD3ENT.D3_DOC,' ') DOCTRF,
		cQuery += " 			SD3CQ.D3_NUMLOTE,
		cQuery += " 			SZP.ZP_NLOTEPR,
		cQuery += " 			SZP.ZP_NLOTELB,		
		cQuery += " 			COALESCE(SB8LIB.B8_SALDO,0) SB8LIB,
		cQuery += " 			COALESCE(SB8TRF.B8_SALDO,0) SB8TRF,
		cQuery += " 			SB8.B8_SALDO SB8PRD		
		cQuery += " FROM "+RetSqlName("SZN")+" SZN
		cQuery += " INNER JOIN "+RetSqlName("SB8")+" SB8
		cQuery += " ON SZN.R_E_C_N_O_ = SB8.B8_XRECSZN
		cQuery += " INNER JOIN "+RetSqlName("SB1")+" SB1
		cQuery += " ON SB1.D_E_L_E_T_ = ' '
		cQuery += " AND SB1.B1_FILIAL = '"+xFilial("SB1")+"'
		cQuery += " AND SB1.B1_COD = SB8.B8_PRODUTO
		cQuery += " INNER JOIN "+RetSqlName("SA1")+" SA1
		cQuery += " ON SA1.D_E_L_E_T_ = ' '
		cQuery += " AND SA1.A1_FILIAL = '"+xFilial("SA1")+"'
		cQuery += " AND SA1.A1_COD = SZN.ZN_CLIENTE
		cQuery += " LEFT OUTER JOIN "+RetSqlName("SD3")+" SD3ENT
		cQuery += " ON SD3ENT.D_E_L_E_T_ = ' '
		cQuery += " AND SD3ENT.D3_FILIAL = '"+xFilial("SD3")+"'
		cQuery += " AND SD3ENT.D3_COD = SB8.B8_PRODUTO
		cQuery += " AND SD3ENT.D3_LOTECTL = SB8.B8_LOTECTL
		cQuery += " AND SD3ENT.D3_NUMLOTE = SB8.B8_NUMLOTE
		cQuery += fRetSqlRec("SD3","SD3ENT","AND ",a_RecsTbl)
		cQuery += " AND SD3ENT.D3_TM > '500'
		cQuery += " LEFT OUTER JOIN "+RetSqlName("SD3")+" SD3CQ
		cQuery += " ON SD3CQ.D_E_L_E_T_ = ' '
		cQuery += " AND SD3CQ.D3_FILIAL = '"+xFilial("SD3")+"'
		cQuery += " AND SD3CQ.D3_COD = SB8.B8_PRODUTO
		cQuery += " AND SD3CQ.D3_LOTECTL = SB8.B8_LOTECTL
		cQuery += " AND SD3CQ.D3_DOC = SD3ENT.D3_DOC
		cQuery += fRetSqlRec("SD3","SD3CQ","AND ",a_RecsTbl)
		cQuery += " AND SD3CQ.D3_TM < '500'
		cQuery += " LEFT OUTER JOIN "+RetSqlName("SZP")+" SZP
		cQuery += " ON SZP.D_E_L_E_T_ = ' '
		cQuery += " AND SZP.ZP_FILIAL = '"+xFilial("SZP")+"'
		cQuery += " AND SZP.ZP_LOTECTL = SB8.B8_LOTECTL
		cQuery += " AND SZP.ZP_NLOTEPR = SD3CQ.D3_NUMLOTE
		cQuery += " LEFT OUTER JOIN "+RetSqlName("SB8")+" SB8TRF
		cQuery += " ON SB8TRF.D_E_L_E_T_ = ' '
		cQuery += " AND SB8TRF.B8_FILIAL = '"+xFilial("SB8")+"'
		cQuery += " AND SB8TRF.B8_PRODUTO = SB8.B8_PRODUTO
		cQuery += " AND SB8TRF.B8_LOTECTL = SB8.B8_LOTECTL
		cQuery += " AND SB8TRF.B8_NUMLOTE = SZP.ZP_NLOTEPR
		cQuery += fRetSqlRec("SB8","SB8TRF","AND ",a_RecsTbl)
		cQuery += " LEFT OUTER JOIN "+RetSqlName("SB8")+" SB8LIB
		cQuery += " ON SB8LIB.D_E_L_E_T_ = ' '
		cQuery += " AND SB8LIB.B8_FILIAL = '"+xFilial("SB8")+"'
		cQuery += " AND SB8LIB.B8_PRODUTO = SB8.B8_PRODUTO
		cQuery += " AND SB8LIB.B8_LOTECTL = SB8.B8_LOTECTL
		cQuery += " AND SB8LIB.B8_NUMLOTE = SZP.ZP_NLOTELB
		cQuery += fRetSqlRec("SB8","SB8LIB","AND ",a_RecsTbl)
		cQuery += " WHERE SZN.D_E_L_E_T_ = ' '
		cQuery += " AND SZN.ZN_FILIAL = '"+xFilial("SZN")+"'
		cQuery += " AND SZN.ZN_LOTEENT = '"+cLotectl+"'
		cQuery += " ORDER BY 2,4,8,9
		//Memowrite("C:\TMPSIGA\PESQ_ETIQ_OLD.TXT",cQuery)
		cQuery := ChangeQuery(cQuery)
		IIF( Select(c_Alias) > 0, (c_Alias)->(DbCloseArea()),)
		TcQuery cQuery New Alias (c_Alias)
		
		
		If !(c_Alias)->(Eof())
			While !(c_Alias)->(Eof())
				c_Cliente := Alltrim((c_Alias)->ZN_CLIENTE)+" - "+ Alltrim((c_Alias)->A1_NREDUZ)
				//[1]Cliente
				//[1][1]Produto Descri็ใo
				//[1][1][1]OP: fardo:
				//[1][1][2]Armazem
				//[1][1][3]Quantidade
				//[1][1][4]Saldo
				If Len(a_DadosP10) = 0
					n_PosP10 := 0					
				Else
					n_PosP10 := aScan(a_DadosP10,{|x|Alltrim(x[1]) == Alltrim(c_Cliente)})	
				EndIf
				If n_PosP10 = 0
					Aadd(a_DadosP10,{c_Cliente,{}})
					n_PosP10 := Len(a_DadosP10)
				EndIf
				
				c_Produto := Alltrim((c_Alias)->B8_PRODUTO)+" - "+Alltrim((c_Alias)->B1_DESC)
				
				If Len(a_DadosP10[n_PosP10][2]) = 0
					n_PosPrdP10 := 0												
				Else
					n_PosPrdP10 := aScan(a_DadosP10[n_PosP10][2],{|x|Alltrim(x[1]) == Alltrim(c_Produto)})
				EndIf
				If n_PosPrdP10 = 0 
					Aadd(a_DadosP10[n_PosP10][2],{c_Produto,{}})
					n_PosPrdP10 := Len(a_DadosP10[n_PosP10][2])	
				EndIf				
				Aadd(a_DadosP10[n_PosP10][2][n_PosPrdP10][2],;
							{Alltrim((c_Alias)->ZN_OP),;
							Alltrim((c_Alias)->B8_XXIDENT),;
							Alltrim((c_Alias)->ZN_LOCAL),;
							(c_Alias)->B8_QTDORI,;
							(c_Alias)->B8_SALDO})
				(c_Alias)->(DbSkip())
			EndDo		
		EndIf
		
		If Len(a_DadosP10) > 0
			aAdd(aVet[nX][9],a_DadosP10)
		Else
			aAdd(aVet[nX][9],{})
		EndIf	
		IIF( Select(c_Alias) > 0, (c_Alias)->(DbCloseArea()),)
	
		//aAdd(aVet[nX][9],{})
		
	EndIf


Next nX

RestArea(aArea)

Return(aVet)

Static Function AptoOP(cOP,aNumSeq,cEtiq,c_Local)

Local aArea		:= GetArea()
Local cQuery 	:= ""
Local cAlias	:= CriaTrab(Nil,.F.)
Local aApto		:= {}
Local aPerda	:= {}
Local cNumSeq	:= ""
Local cDoc
Local nX,nY
Local cPedV,cPedL
local ladp
Local c_ProdF := Posicione("SC2",1,xFilial("SC2")+cOP,"C2_XXPRODF")
Local l_P1Q1	:= .F.
Local l_Sz1 := IIf( !Empty(Alltrim(c_ProdF)),IIF( Posicione("SB1",1,xFilial("SB1")+Alltrim(c_ProdF),"B1_GRUPO") $ '1102.1103.1106.1107',.T.,.F.) ,.F.)
Default c_Local := ""
For nX := 1 To Len(aNumSeq)
	cNumSeq := aNumSeq[nX][1]
	nQtdReq := aNumSeq[nX][2]
	l_P1Q1 	:= aNumSeq[nX][3] //se for verdadeiro, as informacoes que serao tragas serao referentes ao registro do Q1, que tem os dados necessarios
	If !Empty(cNumSeq)
		If !l_P1Q1
			cQuery := "SELECT D3_COD,B1_DESC,D3_LOCAL,B8_LOCAL,D3_QUANT NQUANT,D3_PERDA,D3_LOTECTL,B8_SALDO,B8_EMPENHO,B8_XXIDENT,D3_OP,D3_NUMLOTE,D3_EMISSAO"
			cQuery += " FROM "+RetSQLName("SD3")+" SD3,"+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"
			cQuery += " WHERE SD3.D_E_L_E_T_ = ''"
			cQuery += " AND SB8.D_E_L_E_T_ = ''"
			cQuery += " AND SB1.D_E_L_E_T_ = ''"
			cQuery += " AND D3_FILIAL = '"+xFilial("SD3")+"'"
			cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
			cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
			cQuery += " AND D3_COD = B1_COD"
			cQuery += " AND D3_COD = B8_PRODUTO"
			//cQuery += " AND D3_LOCAL = B8_LOCAL"
			cQuery += " AND D3_LOTECTL = B8_LOTECTL"
			cQuery += " AND D3_NUMLOTE = B8_NUMLOTE"
			cQuery += " AND D3_NUMSEQ IN ('"+cNumSeq+"')"
			cQuery += " AND D3_OP <> ''"
			cQuery += " AND D3_ESTORNO <> 'S'"
			cQuery += " AND D3_CF IN ('PR0','PR1')"
			cQuery += fRetSqlRec("SD3","SD3","AND ",a_RecsTbl)
			cQuery += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
			cQuery += " ORDER BY D3_OP,D3_LOTECTL,B8_LOCAL"
		Else
		    cQuery := " SELECT DISTINCT D3_COD,B1_DESC,D3_LOCAL,'"+c_Local+"' as B8_LOCAL,D3_QUANT NQUANT,D3_PERDA,D3_LOTECTL,B8_SALDO,B8_EMPENHO,'"+cOP+"' AS D3_OP,D3_NUMLOTE,D3_EMISSAO "
			cQuery += " ,( SELECT DISTINCT B8.B8_XXIDENT "
			cQuery += " FROM "+RetSQLName("SD3")+" SD3,"+RetSQLName("SB8")+" B8 "
			cQuery += " WHERE SD3.D_E_L_E_T_ = '' "
			cQuery += " AND B8.D_E_L_E_T_ = ''	"
			cQuery += " AND D3_FILIAL = '"+xFilial("SD3")+"'"
			cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
			cQuery += " AND D3_COD = B8_PRODUTO"
			cQuery += " AND D3_LOTECTL = B8_LOTECTL"
			cQuery += " AND D3_NUMLOTE = B8_NUMLOTE"
			cQuery += " AND D3_NUMSEQ IN ('"+cNumSeq+"')"
			cQuery += " AND D3_ESTORNO <> 'S'"
			cQuery += " AND D3_CF IN ('RE4') AND ROWNUM = 1 )B8_XXIDENT "
			cQuery += " FROM "+RetSQLName("SD3")+" SD3,"+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"
			cQuery += " WHERE SD3.D_E_L_E_T_ = ''"
			cQuery += " AND SB8.D_E_L_E_T_ = ''"
			cQuery += " AND SB1.D_E_L_E_T_ = ''"
			cQuery += " AND D3_FILIAL = '"+xFilial("SD3")+"'"
			cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
			cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
			cQuery += " AND D3_COD = B1_COD"
			cQuery += " AND D3_COD = B8_PRODUTO"
			//cQuery += " AND D3_LOCAL = B8_LOCAL"
			cQuery += " AND D3_LOTECTL = B8_LOTECTL"
			cQuery += " AND D3_NUMLOTE = B8_NUMLOTE"
			cQuery += " AND D3_NUMSEQ IN ('"+cNumSeq+"')"
//			cQuery += " AND D3_OP <> ''"
			cQuery += " AND D3_ESTORNO <> 'S'"
			cQuery += " AND D3_CF IN ('DE4')"
			cQuery += fRetSqlRec("SD3","SD3","AND ",a_RecsTbl)
			cQuery += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
			cQuery += " ORDER BY D3_OP,D3_LOTECTL,B8_LOCAL"
		EndIf
		cQuery := ChangeQuery(cQuery)
		dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

		SC2->(DbSetOrder(1))
		While !(cAlias)->(EOF())
			ladp := RetADPInfo((cAlias)->D3_COD,(cAlias)->D3_OP,(cAlias)->D3_LOTECTL,(cAlias)->D3_NUMLOTE)
			SC2->(DbSeek(xFilial("SC2")+(cAlias)->D3_OP))

			cPedV := ""
			PedVen((cAlias)->D3_COD,(cAlias)->D3_LOTECTL,(cAlias)->D3_NUMLOTE,(cAlias)->B8_LOCAL,@cPedV)

			cPedL := ""
			PedLib((cAlias)->D3_COD,(cAlias)->D3_LOTECTL,(cAlias)->D3_NUMLOTE,(cAlias)->B8_LOCAL,@cPedL)

			cDoc := ""
			DocSaida((cAlias)->D3_COD,(cAlias)->D3_LOTECTL,(cAlias)->D3_NUMLOTE,(cAlias)->B8_LOCAL,@cDoc)
			//aAdd(aApto,{(cAlias)->D3_COD,alltrim((cAlias)->B1_DESC)+if(ladp," - EM ADP",""),(cAlias)->B8_LOCAL,(cAlias)->NQUANT,(cAlias)->B8_XXIDENT,(cAlias)->B8_SALDO,(cAlias)->B8_EMPENHO,Min(nQtdReq,(cAlias)->NQUANT),"",cPedV,cPedL,cDoc,(cAlias)->D3_EMISSAO})			
			If l_Sz1
				fMontaSz1(@aApto,(cAlias)->D3_LOTECTL,(cAlias)->D3_NUMLOTE,(cAlias)->D3_COD)
			Else
				aAdd(aApto,{(cAlias)->D3_COD,alltrim((cAlias)->B1_DESC)+if(ladp," - EM ADP",""),(cAlias)->B8_LOCAL,(cAlias)->NQUANT,(cAlias)->B8_XXIDENT,(cAlias)->B8_SALDO,(cAlias)->B8_EMPENHO,Min(nQtdReq,(cAlias)->NQUANT),"",cPedV,cPedL,cDoc,(cAlias)->D3_EMISSAO})	
			EndIf

			If (cAlias)->D3_PERDA > 0
				aPerda := PerdaOP((cAlias)->D3_OP,cEtiq)
				For nY := 1 To Len(aPerda)
					cDoc := ""
					DocSaida(aPerda[nY][1],aPerda[nY][5],aPerda[nY][8],@cDoc)
					aAdd(aApto,{aPerda[nY][1],aPerda[nY][2],aPerda[nY][3],aPerda[nY][4],aPerda[nY][5],aPerda[nY][6],aPerda[nY][7],Min(nQtdReq,aPerda[nY][4]),"","","",cDoc,aPerda[nY][9]})
				Next nX
			EndIf
			(cAlias)->(DbSkip())
		EndDo

		IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)
	EndIf
Next nX

RestArea(aArea)

Return(aApto)

Static Function PerdaOP(cNumOP,cEtiq)

Local aPerda	:= {}
Local aArea		:= GetArea()
Local cQuery 	:= ""
Local cAlias	:= CriaTrab(Nil,.F.)

cQuery := "SELECT  	SD3.D3_COD,
cQuery += " 		SB1.B1_DESC,
cQuery += " 		SD3.D3_LOCAL,
cQuery += " 		SD3.D3_QUANT,
cQuery += " 		SB8.B8_XXIDENT,
cQuery += " 		SB8.B8_SALDO,
cQuery += " 		SB8.B8_EMPENHO,
cQuery += " 		SB8.B8_NUMLOTE,
cQuery += " 		SD3.D3_EMISSAO
cQuery += " FROM "+RetSQLName("SD3")+" SD3,"+RetSQLName("SB8")+" SB8,"+RetSQLName("SB1")+" SB1"
cQuery += " WHERE SD3.D_E_L_E_T_ = ''"
cQuery += " AND SB8.D_E_L_E_T_ = ''"
cQuery += " AND SB1.D_E_L_E_T_ = ''"
cQuery += " AND D3_FILIAL = '"+xFilial("SD3")+"'"
cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
cQuery += " AND B1_FILIAL = '"+xFilial("SB1")+"'"
cQuery += " AND D3_COD = B1_COD"
cQuery += " AND D3_COD = B8_PRODUTO"
cQuery += " AND D3_LOCAL = B8_LOCAL"
cQuery += " AND D3_LOTECTL = B8_LOTECTL"
cQuery += " AND D3_NUMLOTE = B8_NUMLOTE"
//cQuery += " AND D3_OP = '"+cNumOP+"'"
cQuery += " AND D3_ESTORNO <> 'S'"
cQuery += " AND D3_CF IN ('DE1')"
//cQuery += " AND B8_XXLOTE = '"+cEtiq+"'"
cQuery += " AND B8_LOTECTL = '"+cEtiq+"'"
cQuery += fRetSqlRec("SD3","SD3","AND ",a_RecsTbl)
cQuery += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
cQuery += " AND EXISTS (SELECT 1 FROM "+RETSQLNAME("SBC")+" SBC"
cQuery += "             WHERE BC_FILIAL = '"+xFilial("SBC")+"'"
cQuery += "             AND SBC.D_E_L_E_T_ = ' '
cQuery += "             AND SBC.BC_SEQSD3   = SD3.D3_NUMSEQ"
cQuery += 				fRetSqlRec("SBC","SBC","AND ",a_RecsTbl)
cQuery += "             AND SBC.BC_OP = '"+cNumOP+"' )"
cQuery += " ORDER BY D3_OP,D3_LOTECTL"

cQuery := ChangeQuery(cQuery)
dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

While !(cAlias)->(EOF())
//	aAdd(aPerda,{D3_COD,B1_DESC,D3_LOCAL,D3_QUANT,Substr(D3_LOTECTL,8,3),B8_SALDO,B8_EMPENHO,B8_NUMLOTE,D3_EMISSAO})
	aAdd(aPerda,{(cAlias)->D3_COD,(cAlias)->B1_DESC,(cAlias)->D3_LOCAL,(cAlias)->D3_QUANT,(cAlias)->B8_XXIDENT,(cAlias)->B8_SALDO,(cAlias)->B8_EMPENHO,(cAlias)->B8_NUMLOTE,(cAlias)->D3_EMISSAO})
	(cAlias)->(DbSkip())
EndDo

IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

RestArea(aArea)

Return(aPerda)

Static Function LotesPesq(cLotectl,cCliente,cArmz)

Local aArea		:= GetArea()
Local cQuery 	:= ""
Local cAlias	:= CriaTrab(Nil,.F.)
Local aRet		:= {}

cQuery := "SELECT B8_LOTECTL"
cQuery += " FROM "+RetSQLName("SB8")+" SB8"
cQuery += " WHERE D_E_L_E_T_ = ''"
cQuery += " AND B8_FILIAL = '"+xFilial("SB8")+"'"
cQuery += " AND SUBSTRING(B8_LOTECTL,1,"+Alltrim(Str(Len(Alltrim(cLotectl))))+") LIKE '"+Alltrim(cLotectl)+"'"
cQuery += " AND B8_LOCAL <> '"+c_ArmQld+"'"
If cCliente <> Nil
	cQuery += " AND B8_NUMLOTE = '"+cCliente+"'"
Endif
If cArmz <> Nil .And. !Empty(cArmz)
	cQuery += " AND B8_LOCAL = '"+cArmz+"'"
EndIf

cQuery += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
cQuery += " ORDER BY B8_LOTECTL"

cQuery := ChangeQuery(cQuery)
dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

While !(cAlias)->(EOF())
	aAdd(aRet,(cAlias)->B8_LOTECTL)
	(cAlias)->(DbSkip())
EndDo

IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

RestArea(aArea)

Return(aRet)

Static Function RetEndereco(cProduto,cLocal,cLoteCtl,cNumLote,cArmz)

Local aEnd		:= {}
Local aArea		:= GetArea()
Local aBFArea	:= SBF->(GetArea())

DbSelectArea("SBF")
DbSetOrder(2)
If DbSeek(xFilial("SBF")+cProduto+cLocal+cLoteCtl+cNumLote)
	While !SBF->(EOF()) .And. xFilial("SBF")+cProduto+cLocal+cLoteCtl+cNumLote == BF_FILIAL+BF_PRODUTO+BF_LOCAL+BF_LOTECTL+BF_NUMLOTE
		//If (BF_QUANT - BF_EMPENHO) > 0 .And. aScan(aEnd,BF_LOCALIZ) == 0
			aAdd(aEnd,{BF_LOCALIZ,BF_QUANT,BF_EMPENHO})
		//EndIf
		SBF->(DbSkip())
	EndDo
EndIf

RestArea(aBFArea)
RestArea(aArea)

Return(aEnd)

Static Function DocSaida(cProduto,cLote,cNumLote,cLocal,cDoc)

Local aArea		:= GetArea()
Local cQuery 	:= ""
Local cAlias	:= CriaTrab(Nil,.F.)
Local aDocs		:= {}
Local nY

cQuery := "SELECT DISTINCT D2_DOC"
cQuery += " FROM "+RetSQLName("SD2")+" SD2"
cQuery += " WHERE SD2.D_E_L_E_T_ = ''"
cQuery += " AND D2_FILIAL = '"+xFilial("SD2")+"'"
cQuery += " AND D2_COD = '"+cProduto+"'"
cQuery += " AND D2_LOTECTL = '"+cLote+"'"
cQuery += " AND D2_NUMLOTE = '"+cNumLote+"'"
cQuery += " AND D2_LOCAL = '"+cLocal+"'"
cQuery += fRetSqlRec("SD2","SD2","AND ",a_RecsTbl)
cQuery += " ORDER BY D2_DOC"

cQuery := ChangeQuery(cQuery)
dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

While !(cAlias)->(EOF())
	aAdd(aDocs,(cAlias)->D2_DOC)
	(cAlias)->(DbSKip())
EndDo

IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

For nY := 1 To Len(aDocs)
	cDoc += aDocs[nY]
	If nY <> Len(aDocs)
		cDoc += "/"
	EndIf
Next nY

RestArea(aArea)

Return(aDocs)

Static Function PedLib(cProduto,cLote,cNumLote,cLocal,cDoc)

Local aArea		:= GetArea()
Local cQuery 	:= ""
Local cAlias	:= CriaTrab(Nil,.F.)
Local aDocs		:= {}
Local nY

cQuery := "SELECT DISTINCT C9_PEDIDO"
cQuery += " FROM "+RetSQLName("SC9")+" SC9"
cQuery += " WHERE SC9.D_E_L_E_T_ = ''"
cQuery += " AND C9_FILIAL = '"+xFilial("SC9")+"'"
cQuery += " AND C9_PRODUTO = '"+cProduto+"'"
cQuery += " AND C9_LOTECTL = '"+cLote+"'"
cQuery += " AND C9_NUMLOTE = '"+cNumLote+"'"
cQuery += " AND C9_LOCAL = '"+cLocal+"'"
cQuery += fRetSqlRec("SC9","SC9","AND ",a_RecsTbl)
cQuery += " ORDER BY C9_PEDIDO"

cQuery := ChangeQuery(cQuery)
dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

While !(cAlias)->(EOF())
	aAdd(aDocs,(cAlias)->C9_PEDIDO)
	(cAlias)->(DbSKip())
EndDo

IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

For nY := 1 To Len(aDocs)
	cDoc += aDocs[nY]
	If nY <> Len(aDocs)
		cDoc += "/"
	EndIf
Next nY

RestArea(aArea)

Return(aDocs)

Static Function PedVen(cProduto,cLote,cNumLote,cLocal,cDoc)

Local aArea		:= GetArea()
Local cQuery 	:= ""
Local cAlias	:= CriaTrab(Nil,.F.)
Local aDocs		:= {}
Local nY

cQuery := "SELECT /*+index (SC6,SC6010X)*/ C6_NUM"
cQuery += " FROM "+RetSQLName("SC6")+" SC6"
cQuery += " WHERE SC6.D_E_L_E_T_ = ''"
cQuery += " AND C6_FILIAL = '"+xFilial("SC6")+"'"
cQuery += " AND C6_PRODUTO = '"+cProduto+"'"
cQuery += " AND C6_LOTECTL = '"+cLote+"'"
cQuery += " AND C6_NUMLOTE = '"+cNumLote+"'"
cQuery += " AND C6_LOCAL = '"+cLocal+"'"
cQuery += " ORDER BY C6_NUM"

cQuery := ChangeQuery(cQuery)
dbUseArea( .T.,"TOPCONN",TCGENQRY(,,cQuery),cAlias,.F.,.T.)

While !(cAlias)->(EOF())
	aAdd(aDocs,(cAlias)->C6_NUM)
	(cAlias)->(DbSKip())
EndDo

IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)

For nY := 1 To Len(aDocs)
	cDoc += aDocs[nY]
	If nY <> Len(aDocs)
		cDoc += "/"
	EndIf
Next nY

RestArea(aArea)

Return(aDocs)

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณRetADPInfo บAutor  ณrafael ramos lavinasบ Data ณ  09/13/11  บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ fucao para retornar se o apontamento esta em ADP.          บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AABREU                                                     บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/
static function RetADPInfo(cprod,cop,clotectl,c_NumLote)
local calias
local cqry
local aarea := getarea()
local lret  := .f.

	calias := criatrab(nil,.f.)
	cqry := "SELECT H6_XXADP FROM "+retsqlname("SH6")+" SH6" 
	cqry += " WHERE H6_FILIAL = '"+xfilial("SH6")+"'"
	cqry += " AND H6_OP       = '"+cop+"'"
	cqry += " AND H6_PRODUTO  = '"+cprod+"'"
	cqry += " AND H6_LOTECTL  = '"+clotectl+"'"
	cqry += " AND D_E_L_E_T_  = ''"
	cqry += " AND H6_NUMLOTE  = '"+c_NumLote+"'"
	cqry += " AND H6_XXADP 	 = 'S'"
	cqry += fRetSqlRec("SH6","SH6","AND ",a_RecsTbl)
	cqry := ChangeQuery(cqry)
	tcquery cqry alias (calias) new
	if !(calias)->(eof())
		lret := .T.
	endif
	IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)
	restarea(aarea)

return (lret)

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณRetDadAmos บAutor  ณrafael ramos lavinasบ Data ณ  09/20/11  บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ retorna dados da amostra.                                  บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AABREU                                                     บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/
static function RetDadAmos(cOP,cetq)
local aarea  	:= getarea()
local calias 	:= ""
local aret   	:= {"N","","","","","","","",0}
Local c_PrdAM 	:= ""
	//ฺฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฟ
	//ณarray                                            ณ
	//ณ[01] = "S/N" - Contem Dados [S/N]                ณ
	//ณ[02] = "Perda (Amostra/SBC) = "+Cod Prod.        ณ
	//ณ[03] = "Qtd.Perda (Amostra/SBC) = "+Quant.       ณ
	//ณ[04] = "Empenho (Amostra/SD4) = "+Cod Prod.      ณ
	//ณ[05] = "Qtd. Empenho (Amostra/SD4) = "+Quant.    ณ
	//ณ[06] = "Lote (Amostra/SB8) = "+Cod Prod+NumLote. ณ
	//ณ[07] = "Saldo Lote (Amostra/SB8) = "+Quant.      ณ
	//ณ[08] = "Lote da Mostra"                          ณ
	//ณ[09] = Saldo do Lote.                            ณ
	//ภฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤู

	calias := criatrab(nil,.f.)
	cqry := "SELECT BC_CODDEST,BC_QUANT FROM "+RETSQLNAME("SBC")+" SBC"
	cqry += " WHERE BC_FILIAL = '"+xfilial("SBC")+"'"
	cqry += " AND BC_OP       = '"+cOP+"'"
	cqry += " AND BC_LOTECTL  = '"+cetq+"'"
	cqry += " AND BC_MOTIVO   = 'AM'"
	cqry += fRetSqlRec("SBC","SBC","AND ",a_RecsTbl)
	cqry += " AND D_E_L_E_T_ <> '*'"
	cqry := ChangeQuery(cqry)
	tcquery cqry alias (calias) new
	if !(calias)->(eof())
		aret[01] := "S"
		aret[02] := "Perda (Amostra/SBC) - "+Alltrim((calias)->BC_CODDEST)
		aret[03] := "Qtd.Perda (Amostra/SBC) - "+Alltrim(transform((calias)->BC_QUANT,"@E 999,999,999.9999"))
		c_PrdAM  := Alltrim((calias)->BC_CODDEST)
	endif
	(calias)->(dbclosearea())
	restarea(aarea)

	calias := criatrab(nil,.f.)
	cqry := "SELECT D4_XXPRAMO,D4_XXQTDAM FROM "+RETSQLNAME("SD4")+" SD4"
	cqry += " WHERE D4_FILIAL = '"+xfilial("SD4")+"'"
	cqry += " AND D4_OP       = '"+cOP+"'"
	cqry += " AND D4_LOTECTL  = '"+cetq+"'"
	cqry += " AND D4_XXQTDAM  > 0"
	cqry += " AND D_E_L_E_T_ <> '*'"
	cqry += fRetSqlRec("SD4","SD4","AND ",a_RecsTbl)
	cqry := ChangeQuery(cqry)
	tcquery cqry alias (calias) new
	if !(calias)->(eof())
		aret[01] := "S"
		aret[04] := "Empenho (Amostra/SD4) - "+Alltrim((calias)->D4_XXPRAMO)
		aret[05] := "Qtd.Amostras Empenho (Amostra/SD4) - "+Alltrim(transform((calias)->D4_XXQTDAM,"@E 999,999,999.9999"))
	endif
	IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)
	restarea(aarea)

	calias := criatrab(nil,.f.)
	cqry := "SELECT B8_PRODUTO,B8_LOTECTL,B8_SALDO FROM "+RETSQLNAME("SB8")+" SB8"
	cqry += " WHERE B8_FILIAL = '"+xfilial("SB8")+"'"
	//cqry += " AND SUBSTR(B8_LOTECTL,1,8) = '"+substr(cOP,1,6)+"/7'"
	cqry += " AND B8_LOTECTL   = '"+cEtq+"'"
	cqry += " AND B8_PRODUTO   = '"+c_PrdAM+"'"
	cqry += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
	cqry += " AND D_E_L_E_T_ = ' '"
	cqry := ChangeQuery(cqry)
	tcquery cqry alias (calias) new
	if !(calias)->(eof())
		aret[01] := "S"
		aret[06] := "Lote (Amostra/SB8) - "+Alltrim((calias)->B8_PRODUTO)
		aret[07] := "Saldo Lote (Amostra/SB8) - "+Alltrim(transform((calias)->B8_SALDO,"@E 999,999,999.9999"))
		aret[08] := "Numero do LOTE: "+Alltrim((calias)->B8_LOTECTL)
		aret[09] := (calias)->B8_SALDO
	endif
	IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)
	restarea(aarea)

return (aret)


/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณRetInvCQ บAutor  ณrafael ramos lavinasบ Data ณ  09/26/11    บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ funcao para retornar se o lote veio do inventario CQ.      บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AABREU                                                     บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/
static function RetInvCQ(cetiq)
local lret  := .f.
local calias
local aarea := getarea()
local cqry

	calias := criatrab(nil,.f.)
	cqry := "select * from "+retsqlname("SZC")
	cqry += " where zc_filial  = '"+xfilial("SZC")+"'"
	cqry += " and zc_etiquet   = '"+cetiq+"'"
	cqry += " and d_e_l_e_t_  <> '*'"
	tcquery cqry alias (calias) new
	if !(calias)->(eof())
		lret := .t.
	endif
	IIF (Select(cAlias)>0,(cAlias)->(DbCloseArea()),)
	restarea(aarea)

return (lret)

//aAdd(aApto,{(cAlias)->D3_COD,alltrim((cAlias)->B1_DESC)+if(ladp," - EM ADP",""),(cAlias)->B8_LOCAL,(cAlias)->NQUANT,(cAlias)->B8_XXIDENT,(cAlias)->B8_SALDO,(cAlias)->B8_EMPENHO,Min(nQtdReq,(cAlias)->NQUANT),"",cPedV,cPedL,cDoc,(cAlias)->D3_EMISSAO})
Static Function fMontaSz1(a_Apto,c_Lote,c_NumLote,c_Prod)
/********************************************************
***                                                   ***
***a_APto[1] - Produto                                ***
***a_APto[2] - Descri็ใo                              ***
***a_APto[3] - Local                                  ***
***a_APto[4] - Quant 	 - Somatorio Apontamento      ***
***a_APto[5] - Fardo                                  ***
***a_APto[6] - Saldo MP - Somatorio XXSALDO           ***
***a_APto[7] - Empenho                                ***
***a_APto[8] - Quantidade - Somatorio dos apontamentos***
***a_APto[9] - Local                                  ***
***a_APto[10] - ""                                    ***
***a_APto[11] - cPedv                                 ***
***a_APto[12] - cPedl                                 ***
***a_APto[13] - cDoc                                  ***
***a_APto[14] - D3_Emissao                            ***
*********************************************************/

Local c_Query 		:= ""
Local c_AliasSZ1	:= GEtNExtAlias()
Local a_Sz1Apto		:= {}
Local a_AreaSb1		:=  SB1->(GetArea())

Default c_Lote		:= ""
Default c_NumLote 	:= ""
Default c_Prod 		:= ""

IIF( Select (c_AliasSZ1) > 0, (c_AliasSZ1)->(DbCloseArea()),)
c_Query := " SELECT * 										"+CRLF
c_Query += " FROM "+RetSqlName("SZ1")+" Z1 					"+CRLF
c_Query += " WHERE Z1.D_E_L_E_T_ = ''						"+CRLF
c_Query += " AND Z1_FILIAL = '"+xFilial("SZ1")+"'			"+CRLF
c_Query += " AND Z1_XXPRODU = '"+Alltrim(c_Prod)+"'       	"+CRLF
c_Query += " AND Z1_XXLOTE = '"+Alltrim(c_Lote)+"'        	"+CRLF
c_Query += " AND Z1_XXNLOTE = '"+Alltrim(c_NumLote)+"'		"+CRLF
c_Query += " ORDER BY Z1_FILIAL, Z1_XXPRODU, Z1_XXLOTE, Z1_XXIDENT 	"+CRLF

c_Query := ChangeQuery(c_Query)
TcQuery c_Query New Alias (c_AliasSZ1)

While !(c_AliasSZ1)->(Eof())
	Aadd(a_Sz1Apto,;
					{(c_AliasSZ1)->Z1_XXPRODU,;
					Posicione("SB1",1,xFilial("SB1")+Alltrim((c_AliasSZ1)->Z1_XXPRODU),"B1_DESC"),;
					(c_AliasSZ1)->Z1_XXARMZA,;
					(c_AliasSZ1)->Z1_XXQTDPR,;
					(c_AliasSZ1)->Z1_XXIDENT,;
					(c_AliasSZ1)->Z1_XXSALDO,;
					(c_AliasSZ1)->Z1_XXQTDPR - (c_AliasSZ1)->Z1_XXSALDO,;
					(c_AliasSZ1)->Z1_XXQTDPR,;
					"",;
					"",;
					"",;
					"",;
					(c_AliasSZ1)->Z1_XXDTAP })
	(c_AliasSZ1)->(dbSkip())
ENdDo
IIF( Select (c_AliasSZ1) > 0, (c_AliasSZ1)->(DbCloseArea()),)

If Len(a_Sz1Apto) > 0 
	a_Apto := aClone(a_Sz1Apto)
EndIf	

RestArea(a_AreaSb1)
Return


/*
	Rafael Nicolay - TecnoSum - 08/01/2014
	Fun็ใo que retorna a tes utilizada no P10	
*/

Static Function fRetTesP10(c_Tes,c_NumLote,c_LoteCtl,c_P10NumSeq)

Local a_Area 	:= GetArea()
Local c_Query 	:= ""
Local c_Alias	:= GetnextAlias()

c_Query := " SELECT DISTINCT SD1.D1_TES, SD1.D1_NUMSEQ 
c_Query += " FROM "+RetSqlName("SB8")+" SB8
c_Query += " INNER JOIN PROTHEUS."+RetSqlName("SD1")+" SD1
c_Query += " ON SD1.D_E_L_E_T_ = ' '
c_Query += " AND SD1.R_E_C_N_O_ = SB8.B8_XXRECZN
c_Query += fRetSqlRec("SD1","SD1","AND ",a_RecsTbl)
c_Query += " WHERE SB8.D_E_L_E_T_ = ' '
c_Query += " AND SB8.B8_FILIAL = '"+xFilial("SD1")+"'
c_Query += " AND SB8.B8_LOTECTL = '"+c_LoteCtl+"'
c_Query += " AND SB8.B8_NUMLOTE = '"+c_NumLote+"' "
c_Query += fRetSqlRec("SB8","SB8","AND ",a_RecsTbl)
c_Query := ChangeQuery(c_Query)

IIF(Select(c_Alias) > 0, (c_Alias)->(DbCloseArea()),)
TcQuery c_Query New Alias (c_Alias)
If !(c_Alias)->(Eof())
	c_Tes := Alltrim((c_Alias)->D1_TES)
	c_P10NumSeq := Alltrim((c_Alias)->D1_NUMSEQ)
EndIf

IIF(Select(c_Alias) > 0, (c_Alias)->(DbCloseArea()),)

RestArea(a_Area)

Return
/*
	Rafael Nicolay - DoIt - 31/01/2014
	Fun็ใo quer retornar as informa็๕es de notas de Cobertura do P10
*/
Static Function fRetCobP10(c_P10NumSeq,a_Dados)
Local a_Area 	:= GetArea()
Local c_Query 	:= ""
Local c_Alias	:= GetnextAlias()

c_Query := " SELECT DISTINCT SD1.D1_COD,
c_Query += " 	   SB1.B1_DESC,
c_Query += " 	   SD1.D1_DOC,
c_Query += " 	   SD1.D1_DTDIGIT,
c_Query += " 	   SD1.D1_XXPROPR,
c_Query += " 	   SA1.A1_NREDUZ PROP,
c_Query += " 	   SD1.D1_QUANT,
c_Query += " 	   SD1.D1_XXQTDRE,
c_Query += " 	   SA12.A1_NREDUZ FORN,
c_Query += " 	   0 RECSF1,
c_Query += " 	   SD1.D1_SERIE,
c_Query += " 	   SA12.A1_NREDUZ FORN,
c_Query += " 	   SD1.D1_TES,
c_Query += " 	   SD1.D1_XXNCM,
c_Query += " 	   SD1.D1_XXATEST	   	
c_Query += " FROM PROTHEUS."+RetSqlName("SDH")+" SDH
c_Query += " INNER JOIN PROTHEUS."+RetSqlName("SDH")+" SDH1
c_Query += " ON SDH1.D_E_L_E_T_ = ' ' 
c_Query += " AND SDH1.DH_FILIAL = '"+xFilial("SDH")+"'
c_Query += " AND SDH1.DH_DOC = SDH.DH_DOC
c_Query += " AND SDH1.DH_CLIENTE = SDH.DH_CLIENTE
c_Query += " AND SDH1.DH_SERIE = SDH.DH_SERIE
c_Query += " AND SDH1.DH_ITEM = SDH.DH_ITEM
c_Query += " AND SDH1.DH_TPMOV = '2'
c_Query += " INNER JOIN PROTHEUS."+RetSqlName("SD1")+" SD1
c_Query += " ON SD1.D_E_L_E_T_ = ' '
c_Query += " AND SD1.D1_FILIAL = '"+xFilial("SD1")+"'
c_Query += " AND SD1.D1_NUMSEQ = SDH1.DH_IDENTNF
c_Query += " INNER JOIN PROTHEUS."+RetSqlName("SB1")+" SB1
c_Query += " ON SB1.D_E_L_E_T_ = ' '
c_Query += " AND SB1.B1_FILIAL = '"+xFilial("SB1")+"'
c_Query += " AND SB1.B1_COD = SD1.D1_COD
c_Query += " INNER JOIN PROTHEUS."+RetSqlName("SA1")+" SA1
c_Query += " ON SA1.D_E_L_E_T_ = ' '
c_Query += " AND SA1.A1_FILIAL = '"+xFilial("SA1")+"'
c_Query += " AND SA1.A1_COD = SD1.D1_XXPROPR
c_Query += " INNER JOIN PROTHEUS."+RetSqlName("SA1")+" SA12
c_Query += " ON SA12.D_E_L_E_T_ = ' '
c_Query += " AND SA12.A1_FILIAL = '"+xFilial("SA1")+"'
c_Query += " AND SA12.A1_COD = SD1.D1_FORNECE
c_Query += " WHERE SDH.D_E_L_E_T_ = ' ' 
c_Query += " AND SDH.DH_FILIAL = '"+xFilial("SDH")+"'
c_Query += " AND SDH.DH_IDENTNF = '"+c_P10NumSeq+"'

c_Query := ChangeQuery(c_Query)

IIF(Select(c_Alias) > 0, (c_Alias)->(DbCloseArea()),)
TcQuery c_Query New Alias (c_Alias)
If !(c_Alias)->(Eof())
	Aadd(a_Dados,{	(c_Alias)->D1_COD,;
					(c_Alias)->B1_DESC,;
					(c_Alias)->D1_DOC,;
					(c_Alias)->D1_DTDIGIT,;
					(c_Alias)->D1_XXPROPR,;
					(c_Alias)->PROP,;
					(c_Alias)->D1_QUANT,;
					(c_Alias)->D1_XXQTDRE,;
					(c_Alias)->FORN,;
					(c_Alias)->RECSF1,;
					(c_Alias)->D1_SERIE,;					
					(c_Alias)->FORN,;
					(c_Alias)->D1_TES,;
					(c_Alias)->D1_XXNCM,;
					(c_Alias)->D1_XXATEST;
				})
EndIf

IIF(Select(c_Alias) > 0, (c_Alias)->(DbCloseArea()),)

RestArea(a_Area)
Return


/*
	Rafael Mattos
	Fun็ใo para verificar os RECNOS
*/
Static Function fRetRecs(c_LoteCtl)
Local c_Query	:= ""
Local c_Alias	:= GetNextAlias()
Local a_Ret		:= {}

c_Query := "SELECT MIN(SD1.D1_DTDIGIT) DT_DIGIT"
c_Query	+= " FROM "+RetSqlName("SD1")+" SD1
c_Query	+= " WHERE SD1.D_E_L_E_T_ = ' '
c_Query	+= " AND SD1.D1_FILIAL = '"+xFilial("SD1")+"'
c_Query	+= " AND SD1.D1_LOTECTL = '"+c_LoteCtl+"'

IIF(Select(c_Alias) >0 ,(c_Alias)->(DbCloseArea()),)

TcQuery c_Query New Alias (c_Alias)

If !(c_Alias)->(Eof())
	a_Ret := U_ABRATBL(2,(c_Alias)->DT_DIGIT)
EndIf

IIF(Select(c_Alias) >0 ,(c_Alias)->(DbCloseArea()),)

Return a_Ret

/*
	Fun็ใo que retornar o texto da query
*/

Static Function fRetSqlRec(c_Tabela,c_IdTbQry,c_Expres,a_Rec)
Local c_Ret	:= ""
Local n_Pos	:= aScan(a_Rec,{|x| x[1] = c_Tabela})
If  n_Pos > 0
	c_Ret	:= " "+c_Expres+" "+c_IdTbQry+".R_E_C_N_O_ >= "+cValtoChar(a_Rec[n_Pos][2])+" "
EndIf

Return c_Ret
