#include 'totvs.ch'
#include 'fileio.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} User Function GETXMLNFE
Funcao para leitura de arquivos xml de notas fiscais de entrada da estacao do usuario e envio para estrutura de pastas
do importador de XML padrao do Protheus na versao 12.1.25.

@type  User Function
@author Klaus Wolfgram
@since 29/08/2019
@version 1.0
/*/

Static _cProduto := ''
Static _cFornece := ''
Static _cLojaFor := ''
Static _cCodReg  := ''
Static _cTipoReg := ''
Static _aValid[0]

User Function GETXMLNFE(cFolder)

    Local cMascara  := 'Arquivos XML|*.XML'
    Local cTitulo   := 'Escolha a pasta com os XML'
    Local cDirIni   := 'C:\'
    Local lSalvar   := .T.
    Local lArvore   := .F.
    Local lKeepCase := .T.
    Local nMascara  := 1
    Local nOpcao    := nOR( GETF_LOCALHARD, GETF_RETDIRECTORY)
    Local cTarget   := Nil //alltrim(cGetFile(cMascara, cTitulo, nMascara, cDirIni, lSalvar, nOpcao, lArvore, lKeepCase ))
    Local aFiles    := Nil //directory(iif(substr(cTarget,len(cTarget),1) = '\',cTarget + '*.xml',cTarget + '\*.xml'))
    Local cRaiz     := '\xml_nfe\'
    Local cNGOut    := getNewPar('MV_NGOUT'     ,cRaiz + 'saida\'  )
    Local cNGInn    := getNewPar('MV_NGINN'     ,cRaiz + 'entrada\')
    Local cNGLidos  := getNewPar('MV_NGLIDOS'   ,cRaiz + 'lidos\'  )

    Default cFolder := ''

    IF empty(cFolder)
        cTarget     := alltrim(cGetFile(cMascara, cTitulo, nMascara, cDirIni, lSalvar, nOpcao, lArvore, lKeepCase))
    Else
        cTarget     := cFolder
    EndIF

    aFiles          := directory(iif(substr(cTarget,len(cTarget),1) = '\',cTarget + '*.xml',cTarget + '\*.xml'))

    Private lValid  := .T.

    IF type('INCLUI') = 'U'
        Public INCLUI := .T.
    EndIF

    cNGInn          := if(empty(cNGInn  ),(putMV('MV_NGINN'     ,cRaiz + 'entrada\' ),getMV('MV_NGINN'  )),cNGInn   )
    cNGOut          := if(empty(cNGOut  ),(putMV('MV_NGOUT'     ,cRaiz + 'saida\'   ),getMV('MV_NGOUT'  )),cNGOut   )
    cNGLidos        := if(empty(cNGLidos),(putMV('MV_NGLIDOS'   ,cRaiz + 'lidos\'   ),getMV('MV_NGLIDOS')),cNGLidos )

    iif(.not. existdir(cRaiz    ),makeDir(cRaiz     ),Nil)
    iif(.not. existdir(cNGInn   ),makeDir(cNGInn    ),Nil)
    iif(.not. existdir(cNGOut   ),makeDir(cNGOut    ),Nil)
    iif(.not. existdir(cNGLidos ),makeDir(cNGLidos  ),Nil)

    IF empty(cNGInn);return;EndIF
    IF empty(aFiles);return;EndIF

    processa({|| lValid := vldXML(cTarget,aFiles)},"Analisando XML","Aguarde...")

    IF .not. lValid
        IF .not. msgYesNo('Foram identificadas inconsistencias que nao foram sanadas no carregamento dos arquivos. Deseja continuar com a importacao dos arquivos?')
            return
        EndIF
    EndIF

    processa({|| copia(cTarget,aFiles)},'Copiando arquivos','Aguarde')

return

/*/
Funcao auxiliar para copia dos arquivos
/*/
Static Function copia(cTarget,aFiles)

    Local x
    Local cXML := ''
    Local cArquivo := ''
    Local cNGInn := getMV('MV_NGINN')
    Local nHdl := 0

    Default cTarget := ''
    Default aFiles := {}

    procRegua(len(aFiles))

    IF substr(cTarget,len(alltrim(cTarget)),1) <> '\'; cTarget += '\'; EndIF
    IF substr(cNGInn,len(alltrim(cNGInn)),1) <> '\'; cNGInn += '\'; EndIF

    For x := 1 To len(aFiles)

        incProc(aFiles[x,1])

        cArquivo := cTarget + aFiles[x,1]

        nHdl := FT_FUSE(cArquivo)

        IF nHdl = -1; msgStop("Arquivo não encontrado: " + cArquivo); Loop; EndIF

        cXML := ''

        FT_FGOTOP()

        While .not. FT_FEOF()
            cXML += CRLF + EncodeUTF8(FwNoAccent(DecodeUTF8(FT_FREADLN())))
            FT_FSKIP()
        Enddo

        cXMLAux := cXML

        cXML := strtran(cXML,CRLF,'')

        FT_FUSE()

        IF len(cXML) > 0
            memoWrite(cNGInn + aFiles[x,1], cXML)
        Else
            conout('XML Vazio')
        EndIF

        fErase(cArquivo)

    Next

return

/*/
Funcao auxiliar para validacao dos arquivos XML.
Analisa se para cada arquivo selecionado, os cadastros de fornecedor, produto e produto fornecedor estao de acordo.
Havendo inconsistencias informa ao usuario para que ele possa realizar os devidos ajustes.
/*/
Static Function vldXML(cTarget,aFiles)

    Local x
    Local cFile
    Local lret      := .T.

    Default cTarget := ''
    Default aFiles  := {}

    Private lEmpGrupo := .F.

    IF empty(cTarget) .Or. empty(aFiles);return;EndIF

    procRegua(len(aFiles))

    _aValid := array(0)

    For x := 1 To len(aFiles)
        incProc();cFile   := iif(substr(cTarget,len(cTarget),1) = '\',cTarget,cTarget + '\') + aFiles[x,1];AnalisaXML(cFile)
    Next x

    IF empty(_aValid);return lret;EndIF

    lret := fixErrors()

return lret

/*/
Funcao auxiliar para analise de cada arquivo XML.
Gera uma entrada no array _aValid para cada inconsistencia encontrada no arquivo.
/*/
Static Function AnalisaXML(cFile)

    Local aItens[0]
    Local nItens    := x := nRecSA5 := 0
    Local cXML      := cError := cWarning := cAliasSQL := cCgcFor := cNomFor := cProduto := cPrdFor := ''
    Local lSA2      := .T.
    Local aAllFil   := FwLoadSM0()

    Default cFile   := ''

    Private oXML,oItens,oItem

    IF empty(cFile);return;EndIF
    IF .not. File(cFile);return;EndIF

    FT_FUSE(cFile);FT_FGOTOP();While .not. FT_FEOF(); cXML += FT_FREADLN() + CRLF; FT_FSKIP(); Enddo; FT_FUSE(); cXML := strtran(cXML,'<?xml version="1.0" encoding="UTF-8"?>',''); cXML := strtran(cXML,CRLF,'')

    oXML := XMLParser(cXML,'_',@cError,@cWarning)

    IF oXML = Nil
        msgStop('GETXML -> Erro: ' + alltrim(cError))
        msgStop('GETXML -> Erro: ' + alltrim(cWarning))
        return
    EndIF

    IF type('oXML:_NFEPROC') <> 'O'
        return
    EndIF

    IF type('oXML:_NFEPROC:_NFE') <> 'O'
        return
    EndIF

    cNota   := oXML:_NFEPROC:_NFE:_INFNFE:_IDE:_NNF:TEXT
    cSerie  := oXML:_NFEPROC:_NFE:_INFNFE:_IDE:_SERIE:TEXT
    if type('oXML:_NFEPROC:_NFE:_INFNFE:_EMIT:_CNPJ:TEXT') != "U"
        cCgcFor := oXML:_NFEPROC:_NFE:_INFNFE:_EMIT:_CNPJ:TEXT
    else
        cCgcFor := oXML:_NFEPROC:_NFE:_INFNFE:_EMIT:_CPF:TEXT
    endif
    cNomFor := oXML:_NFEPROC:_NFE:_INFNFE:_EMIT:_XNOME:TEXT
    oFornec := oXML:_NFEPROC:_NFE:_INFNFE:_EMIT
    oItens  := oXML:_NFEPROC:_NFE:_INFNFE:_DET
    aItens  := iif(Valtype(oItens) = 'O',{oItens},oItens)
    nItens  := len(aItens)

    lEmpGrupo := .F.

    For x := 1 To len(aAllFil)
        IF alltrim(cCgcFor) == aAllFil[x,18]
            lEmpGrupo := .T.
        EndIF
    Next

    IF .not. SA2->(dbSetOrder(RetOrder('SA2','A2_FILIAL+A2_CGC')),dbSeek(FWxFilial('SA2')+cCgcFor))
        aadd(_aValid,{'FORNECEDOR',cCgcFor,cNomFor,oXML,oFornec,cNota,cSerie,cNomFor})
        lSA2 := .F.
    Else
        IF SA2->A2_MSBLQL == '1'
            aadd(_aValid,{'FORNECEDORBLQ',cCgcFor,cNomFor,oXML,oFornec,cNota,cSerie,cNomFor})
        EndIF
    EndIF

    For x := 1 To nItens

        oItem       := aItens[x]
        cPrdFor     := oItem:_PROD:_CPROD:TEXT
        cProduto    := Upper(oItem:_PROD:_XPROD:TEXT)

        IF .not. lSA2; aadd(_aValid,{'PRODUTO',cPrdFor,cProduto,oItem,oFornec,cNota,cSerie,cNomFor}); Loop; EndIF

        cAliasSQL   := GetNextAlias()

        BeginSQL Alias cAliasSQL
            SELECT R_E_C_N_O_ RECSA5 FROM %Table:sA5%
            WHERE D_E_L_E_T_    = ' '
            AND A5_FILIAL       = %Exp:xFilial('SA5')%
            AND A5_FORNECE      = %Exp:sA2->A2_COD%
            AND A5_LOJA         = %Exp:sA2->A2_LOJA%
            AND A5_CODPRF       = %Exp:cPrdFor%
        EndSQL

        nRecSA5 := 0

        memoWrite('\data\SQL.sql',getLastQuery()[2])

        (cAliasSQL)->(dbEval({|| nRecSA5 := RECSA5}),dbCloseArea())

        IF nRecSA5 = 0

            IF .not. lEmpGrupo

                aadd(_aValid,{'PRODUTO',cPrdFor,cProduto,oItem,oFornec,cNota,cSerie,cNomFor})

            Else

                cCodFor := '000001'
                cLojaFor := '02'
                cNomeFor := ''
                cNomePrd := ''

                SB1->(dbSetOrder(1), dbSeek(xFilial('SB1')+cPrdFor), cNomePrd := B1_DESC)
                SA2->(dbSetOrder(3), dbSeek(xFilial('SA2')+cCgcFor), cCodFor := A2_COD, cLojaFor := A2_LOJA, cNomeFor := A2_NOME)

                SA5->(dbSetOrder(1))
                SA5->(reclock("SA5",.T.))
                    SA5->A5_FILIAL   := xFilial('SA5')
                    SA5->A5_FORNECE  := alltrim(cCodFor  )
                    SA5->A5_LOJA     := alltrim(cLojaFor )
                    SA5->A5_NOMEFOR  := substr(alltrim(cNomeFor ),1,TamSX3('A5_NOMEFOR')[1])
                    SA5->A5_CODPRF   := alltrim(cPrdFor)
                    SA5->A5_PRODUTO  := alltrim(cPrdFor)
                    SA5->A5_NOMPROD  := substr(cNomePrd,1,TamSX3('A5_NOMPROD')[1])
                SA5->(msunlock())

                nRecSA5 := SA5->(recno())

            EndIF

        Else

            SA5->(dbSetOrder(1),dbGoTo(nRecSA5))
            SB1->(dbSetOrder(1),dbSeek(xFilial(alias())+SA5->A5_PRODUTO))

            IF SB1->B1_MSBLQL == '1'
                aadd(_aValid,{'PRODUTOBLQ',cPrdFor,cProduto,oItem,oFornec,cNota,cSerie,cNomFor})
            EndIF

        EndIF

    Next x

return

/*/
Funcao auxiliar para correcao das inconsistencias encontradas nos arquivos.
Permite o cadastro de fornecedores, produtos e produtoxfornecedor a partir de uma unica tela.
/*/
Static Function fixErrors()

    Local oDlg
    Local oBrw
    Local oTmp
    Local lret      := .T.

    Local bDblClick := {|| fDuploClick()}
    Local aFields[0]

    Local x := 1

    Private cAliasTmp := GetNextAlias()

    IF empty(_aValid); return lret;EndIF

    aadd(aFields,{"NOTA"   ,"C",10,0})
    aadd(aFields,{"SERIE"  ,"C",03,0})
    aadd(aFields,{"FORNEC" ,"C",30,0})
    aadd(aFields,{"CODINC" ,"C",20,0})
    aadd(aFields,{"CMPINC" ,"C",20,0})
    aadd(aFields,{"DSCINC" ,"C",60,0})
    aadd(aFields,{"CODPRO" ,"C",20,0})
    aadd(aFields,{"INDINC" ,"C",05,0})

    oTmp := FWTemporaryTable():New( cAliasTmp )
    oTmp:setFields( aFields )
    oTmp:addIndex("1", {"INDINC"} )
    oTmp:create()

    dbSelectArea(cAliasTmp)

    aEval(_aValid,{|i| (cAliasTmp)->(reclock(cAliasTmp,.T.),CODINC := i[1],CMPINC := i[2],DSCINC := i[3],INDINC := StrZero(x,5),NOTA := i[6], SERIE := i[7], FORNEC := i[8],msunlock()),x++})

    dbGoTop()

    oDlg := TDialog():New(001,100,350,1200	,"Inconsistencias dos arquivos xml"	,,,,,CLR_BLACK,CLR_WHITE,,,.T.)

    oBrw := msSelBr():New(001,001,590,170,,,,oDlg,,,,,bDblClick,,,,,,,.F.,cAliasTmp,.T.,,.F.,,,)
    oBrw:addColumn(TCColumn():New('Nota'            ,{|| (cAliasTmp)->NOTA  },,,,'LEFT',,.F.,.F.,,,,.F.,))
    oBrw:addColumn(TCColumn():New('Serie'           ,{|| (cAliasTmp)->SERIE },,,,'LEFT',,.F.,.F.,,,,.F.,))
    oBrw:addColumn(TCColumn():New('Fornecedor'      ,{|| (cAliasTmp)->FORNEC},,,,'LEFT',,.F.,.F.,,,,.F.,))
    oBrw:addColumn(TCColumn():New('Inconsistencia'  ,{|| (cAliasTmp)->CODINC},,,,'LEFT',,.F.,.F.,,,,.F.,))
    oBrw:addColumn(TCColumn():New('Cod. Registro'   ,{|| (cAliasTmp)->CMPINC},,,,'LEFT',,.F.,.F.,,,,.F.,))
    oBrw:addColumn(TCColumn():New('Descricao'       ,{|| (cAliasTmp)->DSCINC},,,,'LEFT',,.F.,.F.,,,,.F.,))
    oBrw:addColumn(TCColumn():New('Cod. Protheus'   ,{|| (cAliasTmp)->CODPRO},,,,'LEFT',,.F.,.F.,,,,.F.,))
    oBrw:addColumn(TCColumn():New('IndReg'          ,{|| (cAliasTmp)->INDINC},,,,'LEFT',,.F.,.F.,,,,.F.,))

    oDlg:Activate()

    (cAliasTmp)->(dbGoTop())

    While .not. (cAliasTmp)->(eof())
        IF empty((cAliasTmp)->CODPRO)
            lret := .F.
        EndIF
        (cAliasTmp)->(dbSkip())
    Enddo

    oTmp:Delete()

return lret

/*/
Funcao auxiliar de duplo click do item da tela de inconsistencias
/*/
Static Function fDuploClick

    Local lret      := .T.
    Local cTmpInc   := alltrim((cAliasTmp)->CODINC)
    Local cPerg     := iif(cTmpInc = 'PRODUTO','GETXMLPRD','GETXMLFOR')
    Local nOpcao    := 3


    nOpcao  := aviso(cTmpInc,;
               'O registro nao foi encontrado no banco de dados de  forma automatica. Deseja selecionar manualmente ou efetuar um cadastro?',;
                {'Selecionar','Cadastrar','Cancelar'},2)

    CriaPergs()

    IF nOpcao = 3;return .F.;EndIF
    IF nOpcao = 1;selecionar(cPerg);Else;Cadastrar();EndIF

return lret

/*/
Funcao auxiliar para selecao de registro
/*/
Static Function selecionar(cPerg)

    Local lPerg := .F.

    lPerg := pergunte(cPerg,.T.)

    IF .not. lPerg
        return
    EndIF

    While empty(MV_PAR01);pergunte(cPerg,.T.);Enddo

    IF 'PRODUTO' $ alltrim((cAliasTmp)->CODINC)
        IF .not. SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+MV_PAR01));msgStop('O produto selecionado nao foi encontrado'); _cProduto := '';return .F.;Else; _cProduto := MV_PAR01;EndIF
    Else
        IF .not. SA2->(dbSetOrder(1),dbSeek(xFilial('SA2')+MV_PAR01+MV_PAR02));msgStop('O fornecedor nao foi encontrado'); _cFornece := ''; _cLojaFor := '';return .F.;Else; _cFornece := MV_PAR01; _cLojaFor := MV_PAR02; EndIF
    EndIF

    Gravar()

return

/*/
Funcao auxiliar para gravar o registro selecionado
/*/
Static Function Gravar

    IF alltrim((cAliasTmp)->CODINC) = 'PRODUTO'
        GrvProd()
    Else
        GrvForn()
    EndIF

return

/*/
Funcao auxiliar para gravacao dos dados do produto
/*/
Static Function GrvProd

    Local aArea     := (cAliasTmp)->(GetArea())
    Local nIndArr   := (cAliasTmp)->(Val(INDINC))
    Local oForn     := _aValid[nIndArr,5]
//  Local oXML      := _aValid[nIndArr,4]
    Local cCgcFor   := oForn:_CNPJ:TEXT
    Local cCodFor   := SA2->(dbSetOrder(RetOrder('SA2','A2_FILIAL+A2_CGC')),dbSeek(xFilial('SA2')+cCgcFor),A2_COD )
    Local cLojaFor  := SA2->(dbSetOrder(RetOrder('SA2','A2_FILIAL+A2_CGC')),dbSeek(xFilial('SA2')+cCgcFor),A2_LOJA)
    Local cNomeFor  := SA2->(dbSetOrder(RetOrder('SA2','A2_FILIAL+A2_CGC')),dbSeek(xFilial('SA2')+cCgcFor),A2_NOME)
    Local cAliasSQL := ''
    Local cSQL      := ''
    Local nRecSA5   := 0

    IF empty(_cProduto);return .F.;EndIF

    _cTipoReg := (cAliasTmp)->CODINC
    _cCodReg  := (cAliasTmp)->CMPINC

    cAliasSQL       := GetNextAlias()

    BeginSQL Alias cAliasSQL
        SELECT * FROM %Table:sA5%
        WHERE D_E_L_E_T_    = ''
        AND A5_FILIAL       = %Exp:xFilial('SA5')%
        AND A5_FORNECE      = %Exp:alltrim(cCodFor)%
        AND A5_LOJA         = %Exp:alltrim(cLojaFor)%
        AND A5_CODPRF       = %Exp:alltrim(_cCodReg)%
        AND A5_PRODUTO      = %Exp:alltrim(_cProduto)%
    EndSQL

    (cAliasSQL)->(cSQL := GetLastQuery()[2],dbEval({|| nRecSA5 := R_E_C_N_O_}),dbCloseArea())
//  MsgInfo(cSQL)

    IF SA5->(dbSetOrder(1),dbSeek(xFilial('SA5') + cCodFor + cLojaFor + _cProduto))
        IF .not. empty(SA5->A5_CODPRF)
            //MsgInfo('Este produto ja foi relacionado ao fornecedor com outra referencia. Não é possível realizar mais de uma referência com mesmo codigo de produto e fornecedor. Faça um novo cadastro de produto','Referência duplicada')
            IF msgYesNo('Este produto ja foi relacionado ao fornecedor com outro codigo de produto no fornecedor. Deseja substituir por este novo codigo?','Referencia Duplicada')
                SA5->(reclock('SA5',.F.),A5_CODPRF := _cCodReg, msUnlock())
                nRecSA5 := SA5->(recno())
            Else
                return
            EndIF
        Else
            SA5->(Reclock('SA5',.F.),A5_CODPRF := _cCodReg,MsUnlock())
            nRecSA5 := SA5->(recno())
        EndIF
    EndIF

    IF nRecSA5 = 0
        SA5->(dbSetOrder(1),;
                reclock('SA5',.T.),;
                    A5_FILIAL   := xFilial('SA5'),;
                    A5_FORNECE  := alltrim(cCodFor  ),;
                    A5_LOJA     := alltrim(cLojaFor ),;
                    A5_NOMEFOR  := substr(alltrim(cNomeFor ),1,TamSX3('A5_NOMEFOR')[1]),;
                    A5_CODPRF   := substr(alltrim(_cCodReg ),1,TamSX3('A5_CODPRF')[1]),;
                    A5_PRODUTO  := alltrim(_cProduto),;
                    A5_NOMPROD  := Posicione('SB1',1,xFilial('SB1')+_cProduto,'substr(alltrim(B1_DESC),1,TamSX3("A5_NOMPROD")[1])'),;
                msunlock())
    Else
        SA5->(dbSetOrder(1),dbGoTo(nRecSA5))
    EndIF

    (cAliasTmp)->(reclock(cAliasTmp,.F.),CODPRO := _cProduto,msunlock())

    RestArea(aArea)

return

/*/
Funcao auxiliar para gravacao dos dados do fornecedor
/*/
Static Function GrvForn

    Local aArea := (cAliasTmp)->(GetArea())

    IF empty(_cFornece);return .F.;EndIF
    IF empty(_cLojaFor);return .F.;EndIF

    _cTipoReg := (cAliasTmp)->CODINC
    _cCodReg  := (cAliasTmp)->CMPINC

    (cAliasTmp)->(reclock(cAliasTmp,.F.),CODPRO := _cFornece +'-'+ _cLojaFor,msunlock())

    RestArea(aArea)

return

/*/
Funcao auxiliar para cadastro do registro
/*/
Static Function Cadastrar
    iif(alltrim((cAliasTmp)->CODINC) == 'PRODUTO',CadPrd(),CadFor())
return

/*/
Funcao auxiliar para cadastro de produto
/*/
Static Function CadPrd

    Local aArea     := (cAliasTmp)->(GetArea())
    Local nIndArr   := Val((cAliasTmp)->INDINC)
    Local nRecSA5   := 0
    Local oForn     := _aValid[nIndArr,5]
    Local cCgcFor   := oForn:_CNPJ:TEXT
    Local lCodFor   := SA2->(dbSetOrder(RetOrder('SA2','A2_FILIAL+A2_CGC')),dbSeek(xFilial('SA2')+cCgcFor))
    Local aDet      := {} //iif(Valtype(oXML:_NFEPROC:_NFE:_INFNFE:_DET) == 'O',{oXML:_NFEPROC:_NFE:_INFNFE:_DET},oXML:_NFEPROC:_NFE:_INFNFE:_DET)
    Local oPrd
    Local oDlg      := oGrp := oSay := oGet := oBtn := Nil
//  Local oModel := FWLoadModel('MATA010')
    Local cAliasSQL := ''

    Local nPrdPeso  := 0
    Local nOpca     := 0

    Private cPrdCod := cPrdPrf := cPrdNCM := cPrdUM := cPrdDes := cPrdCfop := cPrdTipo := cPrdLoc := cPrdOrig := cPrdGrup := cPrdCtb := ''
    Private oXML    := _aValid[nIndArr,4]
    Private oGetG, oGetP

    IF type('oXML:_PROD') = 'O'
        oPrd        := oXML:_PROD
    Else
        aDet        := iif(type('oXML:_NFEPROC:_NFE:_INFNFE:_DET') == 'O',{oXML:_NFEPROC:_NFE:_INFNFE:_DET},oXML:_NFEPROC:_NFE:_INFNFE:_DET)
        aEval(aDet,{|x| if(alltrim(x:_PROD:_CPROD:TEXT) == alltrim((cAliasTmp)->CMPINC),oPrd := x:_PROD,Nil)})
    EndIF

    IF Valtype(oPrd) = 'U'
        return
    EndIF

//  cCodPrd := Space(TamSX3('B1_COD')[1])
    cPrdCod := CriaVar('B1_COD',.T.)
    cPrdCtb := CriaVar('B1_CONTA',.T.)
    cPrdPrf := oPrd:_CPROD:TEXT
    cPrdNCM := oPrd:_NCM:TEXT
    cPrdUM  := iif(len(oPrd:_UCOM:TEXT) < 2,Padr(oPrd:_UCOM:TEXT,TamSX3('B1_UM')[1]),oPrd:_UCOM:TEXT)
    cPrdDes := Padr(Upper(oPrd:_XPROD:TEXT),TamSX3('B1_DESC')[1])
    cPrdCfop:= oPrd:_CFOP:TEXT
    cPrdTipo:= Space(TamSX3('B1_TIPO')[1])
    cPrdLoc := '01'
    cPrdOrig:= '0'
    cPrdGrup:= Space(TamSX3('B1_GRUPO')[1])
    cPrdTes := Space(TamSX3('B1_TE')[1])
    nPrdPeso:= 0

    IF len(cPrdUM) < 2
        cPrdUM := Space(TamSX3('B1_UM')[1])
    EndIF

    oDlg := TDialog():New(001,001,250,700,"Confirmacao do cadastro",,,,,CLR_BLACK,CLR_WHITE,,,.T.)

    oGrp := TGroup():New(005,005,100,345,'Dados do Produto',oDlg,CLR_BLACK,CLR_WHITE,.T.)

    oSay := TSay():New(015,010,{|| 'Grupo'      },oGrp,,,,,,.T.)
    oSay := TSay():New(015,060,{|| 'Codigo'     },oGrp,,,,,,.T.)
    oSay := TSay():New(040,010,{|| 'Descricao'  },oGrp,,,,,,.T.)
    oSay := TSay():New(040,210,{|| 'Conta Ctb'  },oGrp,,,,,,.T.)
    oSay := TSay():New(065,010,{|| 'NCM'        },oGrp,,,,,,.T.)
    oSay := TSay():New(065,060,{|| 'Un. Med.'   },oGrp,,,,,,.T.)
    oSay := TSay():New(065,110,{|| 'Tipo'       },oGrp,,,,,,.T.)
    oSay := TSay():New(065,160,{|| 'Loc. Padrao'},oGrp,,,,,,.T.)
    oSay := TSay():New(065,210,{|| 'Origem'     },oGrp,,,,,,.T.)
    oSay := TSay():New(065,260,{|| 'ProdFor'    },oGrp,,,,,,.T.)
    oSay := TSay():New(065,300,{|| 'TES Entrada'},oGrp,,,,,,.T.)

    oGetG:= TGet():New(025,010,{|u|if(Pcount()>0, cPrdGrup  := u,cPrdGrup   )},oGrp,030,010,,{||.T.                                         },,,,,,.T.,,,,,.T.,,,,,'cPrdGrup',,,,.T.); oGetG:cF3 := 'SBM'; oGetG:bChange := {|| GetPrd()}
    oGetP:= TGet():New(025,060,{|u|if(Pcount()>0, cPrdCod 	:= u,cPrdCod 	)},oGrp,040,010,,{||.not. empty(cPrdCod)                        },,,,,,.T.,,,,,.T.,,,,,'cPrdCod' ,,,,.T.)
    oGet := TGet():New(050,010,{|u|if(Pcount()>0, cPrdDes 	:= u,cPrdDes 	)},oGrp,150,010,,{||.not. empty(cPrdDes)                        },,,,,,.T.,,,,,.T.,,,,,'cPrdDes' ,,,,.T.)
    oGet := TGet():New(050,210,{|u|if(Pcount()>0, cPrdCtb	:= u,cPrdCtb 	)},oGrp,080,010,,{||.T.                                         },,,,,,.T.,,,,,.T.,,,,,'cPrdCtb' ,,,,.T.); oGet:cF3 := 'CT1'
    oGet := TGet():New(075,010,{|u|if(Pcount()>0, cPrdNCM 	:= u,cPrdNCM 	)},oGrp,040,010,,{||ExistCpo('SYD',cPrdNCM,1)                   },,,,,,.T.,,,,,.T.,,,,,'cPrdNCM' ,,,,.T.)
    oGet := TGet():New(075,060,{|u|if(Pcount()>0, cPrdUM 	:= u,cPrdUM 	)},oGrp,040,010,,{||ExistCpo('SAH',cPrdUM,1 )                   },,,,,,.T.,,,,,.T.,,,,,'cPrdUM'  ,,,,.T.); oGet:cF3 := 'SAH'
    oGet := TGet():New(075,110,{|u|if(Pcount()>0, cPrdTipo 	:= u,cPrdTipo 	)},oGrp,040,010,,{||.not. empty(cPrdTipo)                       },,,,,,.T.,,,,,.T.,,,,,'cPrdTipo',,,,.T.); oGet:cF3 := '02'
    oGet := TGet():New(075,160,{|u|if(Pcount()>0, cPrdLoc	:= u,cPrdLoc 	)},oGrp,040,010,,{||.not. empty(cPrdLoc)                        },,,,,,.T.,,,,,.T.,,,,,'cPrdLoc' ,,,,.T.); oGet:cF3 := 'NNR'
    oGet := TGet():New(075,210,{|u|if(Pcount()>0, cPrdOrig	:= u,cPrdOrig 	)},oGrp,040,010,,{||.not. empty(cPrdOrig)                       },,,,,,.T.,,,,,.T.,,,,,'cPrdOrig',,,,.T.)
    oGet := TGet():New(075,260,{|u|if(Pcount()>0, cPrdPrf   := u,cPrdPrf    )},oGrp,040,010,,{||.not. empty(cPrdPrf)                        },,,,,,.T.,,,,,.T.,,,,,'cPrdPrf' ,,,,.T.); oGet:bWhen := {|| .F.}
    oGet := TGet():New(075,300,{|u|if(Pcount()>0, cPrdTes	:= u,cPrdTes 	)},oGrp,030,010,,{||empty(cPrdTes) .Or. ExistCpo('SF4',cPrdTes) },,,,,,.T.,,,,,.T.,,,,,'cPrdTes' ,,,,.T.); oGet:cF3 := 'SF4'

    oBtn := TButton():New(105,230,"Confirmar", oDlg ,{|| iif(valid(cPrdCod),(nOpca := 1,oDlg:end()),Nil)},45,12,,,,.T.,,'Confirmar')
    oBtn := TButton():New(105,280,"Cancelar" , oDlg ,{|| nOpca := 0,oDlg:end()},45,12,,,,.T.,,'Cancelar' )

    oDlg:lCentered := .T.
    oDlg:Activate()

    IF nOpca <> 1
        return
    EndIF

    /*/
    oModel:setOperation(MODEL_OPERATION_INSERT)
    oModel:Activate()
    oModel:setValue('SB1MASTER','B1_FILIAL' ,xFilial('SB1'))
    oModel:setValue('SB1MASTER','B1_COD'    ,cPrdCod)
    oModel:setValue('SB1MASTER','B1_TIPO'   ,cPrdTipo)
    oModel:setValue('SB1MASTER','B1_DESC'   ,cPrdDes)
    oModel:setValue('SB1MASTER','B1_UM'     ,cPrdUM)
    oModel:setValue('SB1MASTER','B1_POSIPI' ,cPrdNCM)
    oModel:setValue('SB1MASTER','B1_LOCPAD' ,cPrdLoc)
    oModel:setValue('SB1MASTER','B1_GRUPO'  ,cPrdGrup)
    oModel:setValue('SB1MASTER','B1_ORIGEM' ,cPrdOrig)
    /*/

    aCab := {}
    aadd(aCab,{'B1_FILIAL'  ,xFilial('SB1'),Nil})
    aadd(aCab,{'B1_COD'     ,cPrdCod,Nil})
    aadd(aCab,{'B1_TIPO'    ,substr(cPrdTipo,1,TamSX3('B1_TIPO')[1]),Nil})
    aadd(aCab,{'B1_DESC'    ,substr(cPrdDes,1,TamSX3('B1_DESC')[1]),Nil})
    aadd(aCab,{'B1_UM'      ,substr(cPrdUM,1,TamSX3('B1_UM')[1]),Nil})
    aadd(aCab,{'B1_POSIPI'  ,cPrdNCM,Nil})
    aadd(aCab,{'B1_LOCPAD'  ,cPrdLoc,Nil})
    aadd(aCab,{'B1_GRUPO'   ,cPrdGrup,Nil})
    aadd(aCab,{'B1_ORIGEM'  ,cPrdOrig,Nil})
    aadd(aCab,{'B1_TE'      ,cPrdTes,Nil})
    aadd(aCab,{'B1_CONTA'   ,cPrdCtb,Nil})

    lMsErroAuto := .F.

    CT1->(dbSetOrder(1),dbSeek(FWxFilial('CT1')+cPrdCtb))

    IF .not. SYD->(dbSetOrder(1),dbSeek(xFilial('SYD')+cPrdNCM))
        SYD->(reclock('SYD',.t.),YD_FILIAL := xFilial("SYD"),YD_TEC := cPrdNCM,YD_UNID := cPrdUM,msunlock())
    EndIF

    Mata010(aCab,3)

    IF .not. lMsErroAuto
        IF __LSX8
            ConfirmSX8()
        EndIF
//      MsgInfo('Registro incluido')
    Else
        msgStop(MostraErro())
        IF __LSX8
            RollBackSX8()
        EndIF
        return
    EndIF

    IF .not. SB1->(dbSetOrder(1),dbSeek(FWxFilial('SB1')+cPrdCod))
        msgStop('Cadastro nao realizado')
        return
    EndIF

    IF .not. lCodFor
        return
    EndIF

    cAliasSQL := GetNextAlias()

    BeginSQL Alias cAliasSQL
        SELECT * FROM %Table:sA5%
        WHERE D_E_L_E_T_ = ' '
        AND A5_FILIAL   = %Exp:FWxFilial("SA5")%
        AND A5_PRODUTO  = %Exp:sB1->B1_COD%
        AND A5_FORNECE  = %Exp:sA2->A2_COD%
        AND A5_LOJA     = %Exp:sA2->A2_LOJA%
        AND A5_CODPRF   = %Exp:cPrdPrf%
    EndSQL

    (cAliasSQL)->(nRecSA5 := 0, dbEval({|| nRecSA5 := R_E_C_N_O_}), dbCloseArea())

    IF nRecSA5 <> 0
        return
    EndIF

    SA5->(dbSetOrder(1),reclock('SA5',.T.),;
                            A5_FILIAL   := FWxFilial('SA5'),;
                            A5_PRODUTO  := SB1->B1_COD,;
                            A5_NOMPROD  := substr(SB1->B1_DESC,1,TamSX3('A5_NOMPROD')[1]),;
                            A5_FORNECE  := SA2->A2_COD,;
                            A5_LOJA     := SA2->A2_LOJA,;
                            A5_NOMEFOR  := substr(SA2->A2_NOME,1,TamSX3('A5_NOMEFOR')[1]),;
                            A5_CODPRF   := substr(cPrdPrf,1,TamSx3('A5_CODPRF')[1]),;
                        msunlock())

    RestArea(aArea)

    (cAliasTmp)->(reclock(cAliasTmp,.F.),CODPRO := SB1->B1_COD,msunlock())

//  MsgInfo('Produto x Fornecedor confirmado')

return

/*/
Funcao auxiliar para validacao do codigo do produto
/*/
Static Function valid(cPrdCod)

    IF empty(cPrdCod)
        msgStop('Codigo de produto nao informado')
        return .F.
    EndIF

    IF SB1->(dbSetOrder(1),dbSeek(FWxFilial("SB1")+cPrdCod))
        msgStop('O codigo de produto informado ja foi utilizado')
        return .F.
    EndIF

return .T.

/*/
Funcao auxiliar para retorno do codigo do produto com base no prefixo informado
/*/

Static Function GetPrd

    Local cGrupo    := alltrim(cPrdGrup)
    Local cAliasSQL := ''
    Local cWhere    := "B1_COD LIKE '" + cGrupo + "%'"
    Local cLastPrd  := ''
    Local cSQL      := ''

    IF .not. SBM->(dbSetOrder(1),dbSeek(xFilial("SBM")+cGrupo))
        return
    EndIF

    cAliasSQL := GetNextAlias()
    cWhere := "%" + cWhere + "%"

    BeginSQL Alias cAliasSQL
        SELECT IsNull(Max(B1_COD),'') AS B1_COD
        FROM %Table:sB1%
        WHERE D_E_L_E_T_ = ' '
        AND B1_FILIAL = %Exp:xFilial("SB1")%
        AND %Exp:cWhere%
    EndSQL

    (cAliasSQL)->(cSQL := GetLastQuery()[2],dbEval({|| cLastPrd := B1_COD}))
    (cAliasSQL)->(dbCloseArea())

    IF empty(cLastPrd)
        cLastPrd := cGrupo + '0001'
    Else
        cLastPrd := substr(cLastPrd,len(cGrupo) + 1,4)
        cLastPrd := Soma1(cLastPrd)
        SBM->(dbSetOrder(1),dbSeek(xFilial("SBM")+cGrupo),reclock("SBM",.F.),BM_YSEQSB1 := cLastPrd,msunlock())
        cLastPrd := cGrupo + cLastPrd
    EndIF

    cPrdCod := cLastPrd

    oGetP:ctrlRefresh()

return

/*/
//-- Desabilitada --//
Static Function _GetPrd(cPrefix)

    Local cNovoCod := ''
    Local cAliasSQL := ''
    Local cWhere := ''

    Default cPrefix := ''

    IF empty(cPrefix)
        return cNovoCod
    EndIF

    IF len(alltrim(cPrefix)) > 5
        return cPrefix
    EndIF

    cAliasSQL   := GetNextAlias()
    cWhere      := "B1_COD LIKE '" + alltrim(cPrefix) + "0" + "%' "
    cWhere      := "%" + cWhere + "%"

    BeginSQL Alias cAliasSQL
        SELECT IsNull(MAX(B1_COD),'0') AS B1_COD FROM %Table:sB1% WHERE D_E_L_E_T_ = ' ' AND B1_FILIAL = %Exp:FWxFilial('SB1')% AND %Exp:cWhere% AND len(RTRIM(LTRIM(B1_COD))) = 8
    EndSQL

    cCod := alltrim((cAliasSQL)->B1_COD)

    IF cCod = '0'
        return alltrim(cPrefix) + StrZero(1,6)
    EndIF

    nTam := len(strtran(cCod,alltrim(cPrefix),''))
    cNovoCod := strtran(cCod,alltrim(cPrefix),'')
    cNovoCod := Val(cNovoCod) + 1
    cNovoCod := StrZero(cNovoCod,nTam)
    cNovoCod := alltrim(cPrefix) + cNovoCod

return cNovoCod
/*/

/*/
Funcao auxiliar para cadastro de fornecedor
/*/
Static Function CadFor

    Local aArea := (cAliasTmp)->(GetArea())
    Local aDados[0]
    Local nIndArr := Val((cAliasTmp)->INDINC)
    Local oXML := _aValid[nIndArr,4]
//  Local oModel := FWLoadModel("MATA020")
    Local cCodFor := cLojFor := cNomFor := cNReduz := cCgcFor := cTipoPes := cInscEst := cEndFor := cNrEnd := cCepFor := cBairro := cCodMun := cMunFor := cUFFor := cPaisFor := cPaisBc := cFoneFor := cCodNat := cCodPag := ''
    Local cAliasSQL := cSQL := ''
    Local lFor := .F.
    Local xAux
    Local nOpca := 0

    Private oEmit := oXML:_NFEPROC:_NFE:_INFNFE:_EMIT
    Private oEndEmit := oEmit:_ENDEREMIT
    Private lMsErroAuto := .F.

    cCodFor := CriaVar('A2_COD',.T.)
    cLojFor := CriaVar('A2_LOJA',.T.)
    cCodNat := CriaVar('A2_NATUREZ',.T.)
    cCodPag := CriaVar('A2_COND',.T.)
    cContaCtb := CriaVar('A2_CONTA',.T.)

    cCgcFor := alltrim(oEmit:_CNPJ:TEXT)
    cTipoPes:= iif(len(cCgcFor) >= 14,'J',iif(empty(cCgcFor),'X','F'))
    cInscEst:= oEmit:_IE:TEXT
    cNomFor := FwNoAccent(Upper(substr(oEmit:_XNOME:TEXT,1,TamSX3('A2_NOME')[1])))
    cNReduz := FwNoAccent(Upper(substr(oEmit:_XNOME:TEXT,1,TamSX3('A2_NREDUZ')[1])))
    cEndFor := FwNoAccent(Upper(oEndEmit:_XLGR:TEXT))
    cNrEnd  := FwNoAccent(Upper(oEndEmit:_NRO:TEXT))
    cBairro := FwNoAccent(Upper(oEndEmit:_XBAIRRO:TEXT))
    cCepFor := oEndEmit:_CEP:TEXT
    cCodMun := substr(oEndEmit:_CMUN:TEXT,3)
    cMunFor := FwNoAccent(Upper(oEndEmit:_XMUN:TEXT))
    cUFFor  := Upper(oEndEmit:_UF:TEXT)
    cPaisFor:= iif(type('oEndEmit:_CPAIS:TEXT') == 'C',substr(oEndEmit:_CPAIS:TEXT,1,3),Space(TamSX3('A2_PAIS')[1])) //substr(oEndEmit:_CPAIS:TEXT,1,3)
    cPaisBc := iif(type('oEndEmit:_CPAIS:TEXT') == 'C',oEndEmit:_CPAIS:TEXT,Space(TamSX3('A2_CODPAIS')[1]))
    cFoneFor:= iif(type('oEndEmit:_FONE:TEXT') == 'C',oEndEmit:_FONE:TEXT,Space(TamSX3('A2_TEL')[1]))
    cPaisBc := StrZero(Val(cPaisBC),5)

    IF empty(cCodFor); cCodFor := &('StaticCall(APPG003,getCod)');cLojFor := StrZero(1,TamSx3('A2_LOJA')[1]);EndIF

    IF len(cCgcFor) >= 14

        IF SA2->(dbSetOrder(RetOrder('SA2','A2_FILIAL+A2_CGC')),dbSeek(xFilial('SA2') + cCgcFor))
            MsgInfo('Este CNPJ ja existe na base de dados')
            RestArea(aArea)
            (cAliasTmp)->(reclock(cAliasTmp,.F.),;
                    CODPRO := SA2->A2_COD + '-' + SA2->A2_LOJA,;
                   msunlock())
            IF __LSX8;RollBackSX8();EndIF
            return
        EndIF

        cAliasSQL := GetNextAlias()

        BeginSQL Alias cAliasSQL
            SELECT * FROM %Table:sA2%
            WHERE D_E_L_E_T_ = ' '
            AND A2_FILIAL = %Exp:xFilial("SA2")%
            AND SUBSTRING(A2_CGC,1,8) = %Exp:substr(cCgcFor,1,8)%
            ORDER BY A2_FILIAL,A2_COD,A2_LOJA
        EndSQL

        (cAliasSQL)->(cSQL := GetLastQuery()[2],dbEval({|| cCodFor := A2_COD, cLojFor := A2_LOJA, xAux := A2_NOME, lFor := .T.}),dbCloseArea())

        IF .not. empty(xAux)
            IF msgYesNo('A raiz do cnpj ja foi utilizado no fornecedor ' + xAux + '. Deseja cadastrar o fornecedor informado no xml como uma nova loja do fornecedor encontrado?')
                cLojFor := Soma1(cLojFor)
                IF __LSX8;RollBackSX8();EndIF
            Else
                IF __LSX8;ConfirmSX8();EndIF
            EndIF
        Else
            IF __LSX8;ConfirmSX8();EndIF
        EndIF
    Else
        IF __LSX8;ConfirmSX8();EndIF
    EndIF

    oDlg := TDialog():New(001,001,400,700,"Confirmacao do cadastro",,,,,CLR_BLACK,CLR_WHITE,,,.T.)

    oGrp := TGroup():New(005,005,170,345,'Dados do Fornecedor',oDlg,CLR_BLACK,CLR_WHITE,.T.)

    oSay := TSay():New(015,010,{|| 'Codigo'     },oGrp,,,,,,.T.)
    oSay := TSay():New(015,060,{|| 'Loja'       },oGrp,,,,,,.T.)
    oSay := TSay():New(040,010,{|| 'Nome'       },oGrp,,,,,,.T.)
    oSay := TSay():New(040,180,{|| 'Nome Reduz' },oGrp,,,,,,.T.)
    oSay := TSay():New(065,010,{|| 'Tip. Pes.'  },oGrp,,,,,,.T.)
    oSay := TSay():New(065,050,{|| 'CPF/CNPJ'   },oGrp,,,,,,.T.)
    oSay := TSay():New(065,100,{|| 'Insc. Est.' },oGrp,,,,,,.T.)
    oSay := TSay():New(090,010,{|| 'Logradouro' },oGrp,,,,,,.T.)
    oSay := TSay():New(090,170,{|| 'Nr.'        },oGrp,,,,,,.T.)
    oSay := TSay():New(090,200,{|| 'Bairro'     },oGrp,,,,,,.T.)
    oSay := TSay():New(115,010,{|| 'Cod. Mun.'  },oGrp,,,,,,.T.)
    oSay := TSay():New(115,050,{|| 'Municipio'  },oGrp,,,,,,.T.)
    oSay := TSay():New(115,120,{|| 'Estado'     },oGrp,,,,,,.T.)
    oSay := TSay():New(115,150,{|| 'Pais'       },oGrp,,,,,,.T.)
    oSay := TSay():New(115,180,{|| 'Telefone'   },oGrp,,,,,,.T.)
    oSay := TSay():New(140,010,{|| 'Natureza'   },oGrp,,,,,,.T.)
    oSay := TSay():New(140,050,{|| 'Cond. Pagto'},oGrp,,,,,,.T.)
    oSay := TSay():New(140,180,{|| 'Conta Ctb'  },oGrp,,,,,,.T.)

    oGet := TGet():New(025,010,{|u|if(Pcount()>0, cCodFor 	:= u,cCodFor 	)},oGrp,040,010,,{||.not. empty(cCodFor)                        },,,,,,.T.,,,,,.T.,,,,,'cCodFor' ,,,,.T.)
    oGet := TGet():New(025,060,{|u|if(Pcount()>0, cLojFor 	:= u,cLojFor 	)},oGrp,020,010,,{||.not. empty(cLojFor)                        },,,,,,.T.,,,,,.T.,,,,,'cLojFor' ,,,,.T.)
    oGet := TGet():New(050,010,{|u|if(Pcount()>0, cNomFor 	:= u,cNomFor 	)},oGrp,150,010,,{||.not. empty(cNomFor)                        },,,,,,.T.,,,,,.T.,,,,,'cNomFor' ,,,,.T.); oGet:bWhen := {|| .F.}
    oGet := TGet():New(050,180,{|u|if(Pcount()>0, cNReduz 	:= u,cNReduz 	)},oGrp,100,010,,{||.not. empty(cNReduz)                        },,,,,,.T.,,,,,.T.,,,,,'cNReduz' ,,,,.T.)
    oGet := TGet():New(075,010,{|u|if(Pcount()>0, cTipoPes 	:= u,cTipoPes 	)},oGrp,030,010,,{||cTipoPes $ 'F/J/O/ '                        },,,,,,.T.,,,,,.T.,,,,,'cTipoPes',,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(075,050,{|u|if(Pcount()>0, cCgcfor 	:= u,cCgcFor 	)},oGrp,060,010,,{||.T.                                         },,,,,,.T.,,,,,.T.,,,,,'cCgcFor' ,,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(075,120,{|u|if(Pcount()>0, cInscEst	:= u,cInscEst 	)},oGrp,040,010,,{||.T.                                         },,,,,,.T.,,,,,.T.,,,,,'cInscEst',,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(100,010,{|u|if(Pcount()>0, cEndFor	:= u,cEndFor 	)},oGrp,150,010,,{||.not. empty(cEndFor)                        },,,,,,.T.,,,,,.T.,,,,,'cEndFor' ,,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(100,170,{|u|if(Pcount()>0, cNrEnd	:= u,cNrEnd 	)},oGrp,020,010,,{||.T.                                         },,,,,,.T.,,,,,.T.,,,,,'cNrEnd'  ,,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(100,200,{|u|if(Pcount()>0, cBairro	:= u,cBairro 	)},oGrp,040,010,,{||.not. empty(cBairro)                        },,,,,,.T.,,,,,.T.,,,,,'cBairro' ,,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(125,010,{|u|if(Pcount()>0, cCodMun	:= u,cCodMun 	)},oGrp,030,010,,{||.not. empty(cCodMun)                        },,,,,,.T.,,,,,.T.,,,,,'cCodMun' ,,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(125,050,{|u|if(Pcount()>0, cMunFor	:= u,cMunFor 	)},oGrp,060,010,,{||.not. empty(cMunFor)                        },,,,,,.T.,,,,,.T.,,,,,'cMunFor' ,,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(125,120,{|u|if(Pcount()>0, cUFFor	:= u,cUFFor 	)},oGrp,020,010,,{||.not. empty(cUFFor)                         },,,,,,.T.,,,,,.T.,,,,,'cUFFor'  ,,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(125,150,{|u|if(Pcount()>0, cPaisFor	:= u,cPaisFor 	)},oGrp,020,010,,{||.not. empty(cPaisFor)                       },,,,,,.T.,,,,,.T.,,,,,'cPaisFor',,,,.T.); oGet:bWhen := {|| .F. }
    oGet := TGet():New(125,180,{|u|if(Pcount()>0, cFoneFor	:= u,cFoneFor 	)},oGrp,050,010,,{||.not. empty(cFoneFor)                       },,,,,,.T.,,,,,.T.,,,,,'cFoneFor',,,,.T.)
    oGet := TGet():New(150,010,{|u|if(Pcount()>0, cCodNat	:= u,cCodNat 	)},oGrp,040,010,,{||empty(cCodNat) .Or. ExistCpo('SED',cCodNat) },,,,,,.T.,,,,,.T.,,,,,'cCodNat' ,,,,.T.);oGet:cF3 := 'SED'
    oGet := TGet():New(150,050,{|u|if(Pcount()>0, cCodPag	:= u,cCodPag 	)},oGrp,040,010,,{||empty(cCodPag) .Or. ExistCpo('SE4',cCodPag) },,,,,,.T.,,,,,.T.,,,,,'cCodPag' ,,,,.T.);oGet:cF3 := 'SE4'
    oGet := TGet():New(150,180,{|u|if(Pcount()>0, cContaCtb	:= u,cContaCtb 	)},oGrp,080,010,,{||.T.                                         },,,,,,.T.,,,,,.T.,,,,,'cContaCtb',,,,.T.);oGet:cF3 := 'CT1'

    oBtn := TButton():New(180,230,"Confirmar", oDlg ,{|| iif(validfor(cCodFor,cLojFor,cCodNat,cCodPag),(nOpca := 1,oDlg:end()),Nil)},45,12,,,,.T.,,'Confirmar')
    oBtn := TButton():New(180,280,"Cancelar" , oDlg ,{|| nOpca := 0,oDlg:end()},45,12,,,,.T.,,'Cancelar' )

    oDlg:lCentered := .T.
    oDlg:Activate()

    IF nOpca <> 1
        return
    EndIF

    CT1->(dbSetOrder(1),dbSeek(FWxFilial('CT1')+cContaCtb))

    aadd(aDados,{"A2_COD",cCodFor,Nil})
    aadd(aDados,{"A2_LOJA",cLojFor,Nil})
    aadd(aDados,{"A2_CGC",cCgcFor,Nil})
    aadd(aDados,{"A2_END",substr(cEndFor,1,TamSX3('A2_END')[1]),Nil})
    aadd(aDados,{"A2_NOME",substr(cNomFor,1,TamSX3('A2_NOME')[1]),Nil})
    aadd(aDados,{"A2_NREDUZ",substr(cNReduz,1,TamSX3('A2_NREDUZ')[1]),Nil})
    aadd(aDados,{"A2_BAIRRO",substr(cBairro,1,TamSX3('A2_BAIRRO')[1]),Nil})
    aadd(aDados,{"A2_NR_END",cNrEnd,Nil})
    aadd(aDados,{"A2_END",substr(cEndFor,1,TamSX3('A2_END')[1]),Nil})
    aadd(aDados,{"A2_BAIRRO",substr(cBairro,1,TamSX3('A2_BAIRRO')[1]),Nil})
    aadd(aDados,{"A2_EST",substr(cUFFor,1,TamSX3('A2_EST')[1]),Nil})
    aadd(aDados,{"A2_COD_MUN",cCodMun,Nil})
    aadd(aDados,{"A2_MUN",substr(cMunFor,1,TamSX3('A2_MUN')[1]),Nil})
    aadd(aDados,{"A2_TEL",cFoneFor,Nil})
    aadd(aDados,{"A2_INSCR",cInscEst,Nil})
    aadd(aDados,{"A2_TIPO",cTipoPes,Nil})
    aadd(aDados,{"A2_PAIS",cPaisFor,Nil})
    aadd(aDados,{"A2_CODPAIS",cPaisBC,Nil})
    aadd(aDados,{"A2_NATUREZ",cCodNat,Nil})
    aadd(aDados,{'A2_COND',cCodPag,Nil})
    aadd(aDados,{'A2_CONTA',cContaCtb,Nil})

    Mata020(aDados,3)

    IF lMsErroAuto
        MostraErro()
        IF __LSX8;RollBackSX8();EndIF
    Else
        //MsgInfo('Fornecedor cadastrado' + CRLF + "Codigo: " + cCodFor + "Loja: " + cLojFor)
        IF __LSX8;ConfirmSX8();EndIF
        (cAliasTmp)->(reclock(cAliasTmp,.F.),;
                    CODPRO := cCodFor + '-' + cLojFor,;
                   msunlock())
    EndIF

    RestArea(aArea)

return

/*/
Funcao auxiliar para validacao do cadastro do fornecedor
/*/
Static Function validfor(cCodFor,cLojFor,cCodNat,cCodPag)

    IF SA2->(dbSetOrder(1),dbSeek(FWxFilial('SA2')+cCodFor+cLojFor)); msgStop('Já há um fornecedor cadastrado com esse codigo e loja' + CRLF + SA2->A2_NOME); return .F.; EndIF
    IF .not. empty(cCodNat);IF .not. SED->(dbSetOrder(1),dbSeek(FWxFilial('SED')+cCodNat)); msgStop('A natureza informada não foi encontrada no banco de dados'); return .F.; EndIF; EndIF
    IF .not. empty(cCodPag);IF .not. SE4->(dbSetOrder(1),dbSeek(FWxFilial('SE4')+cCodPag)); msgStop('A condição de pagamento informada não foi encontrada no banco de dados'); return .F.; EndIF; EndIF

return .T.

/*/
Funcao Auxiliar para criacao do grupo de perguntas
/*/
Static Function CriaPergs

    Local cPerg := 'GETXMLPRD'

    cPerg := PADR(cPerg,10)

	IF .not. SX1->(dbSetOrder(1),dbSeek(cPerg + '01'))
		SX1->(reclock("SX1",.T.))
			SX1->X1_GRUPO	 	:= cPerg
			SX1->X1_ORDEM 		:= '01'
			SX1->X1_PERGUNT		:= 'Produto?'
			SX1->X1_PERSPA		:= 'Produto?'
			SX1->X1_PERENG		:= 'Produto?'
			SX1->X1_VARIAVL		:= 'MV_CH1'
			SX1->X1_TIPO		:= 'C'
			SX1->X1_TAMANHO		:= TamSX3('B1_COD')[1]
			SX1->X1_DECIMAL		:= 0
			SX1->X1_PRESEL		:= 0
			SX1->X1_GSC			:= 'G'
			SX1->X1_VALID		:= ''
			SX1->X1_VAR01		:= 'MV_PAR01'
			SX1->X1_F3			:= 'SB1'
		SX1->(msunlock())
	EndIF

    cPerg := 'GETXMLFOR'
    cPerg := PADR(cPerg,10)

	IF .not. SX1->(dbSetOrder(1),dbSeek(cPerg + '01'))
		SX1->(reclock("SX1",.T.))
			SX1->X1_GRUPO	 	:= cPerg
			SX1->X1_ORDEM 		:= '01'
			SX1->X1_PERGUNT		:= 'Fornecedor?'
			SX1->X1_PERSPA		:= 'Fornecedor?'
			SX1->X1_PERENG		:= 'Fornecedor?'
			SX1->X1_VARIAVL		:= 'MV_CH1'
			SX1->X1_TIPO		:= 'C'
			SX1->X1_TAMANHO		:= TamSX3('A2_COD')[1]
			SX1->X1_DECIMAL		:= 0
			SX1->X1_PRESEL		:= 0
			SX1->X1_GSC			:= 'G'
			SX1->X1_VALID		:= ''
			SX1->X1_VAR01		:= 'MV_PAR01'
			SX1->X1_F3			:= 'SA2'
		SX1->(msunlock())
	EndIF

	IF .not. SX1->(dbSetOrder(1),dbSeek(cPerg + '02'))
		SX1->(reclock("SX1",.T.))
			SX1->X1_GRUPO	 	:= cPerg
			SX1->X1_ORDEM 		:= '02'
			SX1->X1_PERGUNT		:= 'Loja?'
			SX1->X1_PERSPA		:= 'Loja?'
			SX1->X1_PERENG		:= 'Loja?'
			SX1->X1_VARIAVL		:= 'MV_CH1'
			SX1->X1_TIPO		:= 'C'
			SX1->X1_TAMANHO		:= TamSX3('A2_LOJA')[1]
			SX1->X1_DECIMAL		:= 0
			SX1->X1_PRESEL		:= 0
			SX1->X1_GSC			:= 'G'
			SX1->X1_VALID		:= ''
			SX1->X1_VAR01		:= 'MV_PAR02'
			SX1->X1_F3			:= 'SA2'
		SX1->(msunlock())
	EndIF

return
