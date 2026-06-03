#include 'totvs.ch'

/*/{Protheus.doc} User Function PE01NFESEFAZ
    Ponto de entrada para edicao de dados da nota fiscal antes da geracao do xml.
    @type  User Function
    @author Klaus Wolfgram
    @since 28/01/2021
    @version 1.0
    /*/

User Function PE01NFESEFAZ

    Local aParam := PARAMIXB
    Local aAreaSD2 := SD2->(GetArea())
    Local aAreaSC5 := SC5->(GetArea())
    Local cCfopMsg := AllTrim(GetNewPar('ZZ_MSGNFE','5101,6101,5102,6102'))

    /*/
    aProd       := PARAMIXB[1]
    cMensCli    := PARAMIXB[2]
    cMensFis    := PARAMIXB[3]
    aDest       := PARAMIXB[4]
    aNota       := PARAMIXB[5]
    aInfoItem   := PARAMIXB[6]
    aDupl       := PARAMIXB[7]
    aTransp     := PARAMIXB[8]
    aEntrega    := PARAMIXB[9]
    aRetirada   := PARAMIXB[10]
    aVeiculo    := PARAMIXB[11]
    aReboque    := PARAMIXB[12]
    aNfVincRur  := PARAMIXB[13]
    aEspVol     := PARAMIXB[14]
    aNfVinc     := PARAMIXB[15]
    aDetPag     := PARAMIXB[16]
    aObsCont    := PARAMIXB[17]
    aProcRef    := PARAMIXB[18]
    /*/

    SD2->(dbSetOrder(3))
	SD2->(dbSeek(SF2->(F2_FILIAL+F2_DOC+F2_SERIE+F2_CLIENTE+F2_LOJA)))

/*
    IF AllTrim(SD2->D2_CF) $ cCfopMsg
        aParam[2] += ' ' + "Base de calculo reduzida conforme Art. 70, inciso XX, Decreto n 1090-R/2002"
    EndIF
*/

    SC5->(dbSetOrder(1))
    SC5->(dbSeek(SD2->(D2_FILIAL+D2_PEDIDO)))

    IF .Not. Empty(SC5->C5_YMSGNFE)
        aParam[2] += ' ' + SC5->C5_YMSGNFE
    EndIF

    RestArea(aAreaSD2)
    RestArea(aAreaSC5)
    
Return aParam
