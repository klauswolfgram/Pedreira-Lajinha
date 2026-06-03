#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG005
    Programa para ajuste de casas decimais.
    @type  User Function
    @author Klaus Wolfgram
    @since 20/10/2020
    @version 1.0
    /*/

User Function APPG005

    Private oProcess := MsNewProcess():New({|| fExecuta()},'Alterando arquivos','Aguarde...')

    IF MsgYesNo("Confirma a execucao da rotina?")
        oProcess:activate()
    EndIF    
    
Return

Static Function fExecuta

    Local aCampos := fCampos()
    Local cCampo
    Local x,y

    oProcess:setRegua1(Len(aCampos))

    For x := 1 To Len(aCampos)

        oProcess:incRegua1('Tabela: ' + aCampos[x,1])

        IF Empty(aCampos[x,1])
            Loop
        EndIF    

        IF .Not. SX2->(dbSetOrder(1),dbSeek(AllTrim(aCampos[x,1])))
            Loop
        EndIF    

        oProcess:setRegua2(Len(aCampos[x,2]))

        For y := 1 To Len(aCampos[x,2])

            cCampo := AllTrim(aCampos[x,2,y])

            oProcess:incRegua2('Campo: ' + cCampo)
            
            IF SX3->(dbSetOrder(2),dbSeek(cCampo))
                SX3->(reclock('SX3',.F.),X3_TAMANHO := 14, X3_DECIMAL := 4, X3_PICTURE := '@E 999,999,999.9999',msunlock())  
            EndIF

        Next 

        X31UpdTable(SX2->X2_CHAVE)

    Next 

    MsgInfo('Fim')

Return

Static Function fCampos

    Local cTxt := ''
    Local aCampos[0]

    cTxt += CRLF + 'SC6 - PEDIDOS DE VENDA: C6_QTDVEN, C6_QTDLIB, C6_QTDLIB2, C6_SLDALIB, C6_QTDENT, C6_QTDENT2, C6_PRUNIT, C6_PRCVEN, C6_QTDEMP, C6_QTDEMP2, C6_QTDRESE, C6_VALDESC
    cTxt += CRLF + 'SC9 - QTD LIBERADAS: C9_QTDLIB, C9_PRCVEN, C9_QTDRESE, C9_QTDLIB2
    cTxt += CRLF + 'SD2 - NOTAS DE SAIDA: D2_QUANT, D2_QTSEGUM, D2_PRCVEN, D2_PRUNIT, D2_QTDEDEV, D2_VALDEV, D2_QTDAFAT
    cTxt += CRLF + 'SD4 - EMPENHOS: D4_QUANT, D4_QTDEORI, D4_QTSEGUM
    cTxt += CRLF + 'SCK - ORCAMENTOS: CK_QTDVEN, CK_PRCVEN, CK_PRUNIT
    cTxt += CRLF + 'ADB - CONTRATO DE PARCERIA: ADB_QUANT, ADB_PRCVEN, ADB_PRUNIT, ADB_UNSVEN, ADB_QTDENT, ADB_QTDEMP
    cTxt += CRLF + 'SC7 - PEDIDO DE COMPRAS: C7_QUANT, C7_QTSEGUM, C7_QUJE, C7_PRECO
    cTxt += CRLF + 'SC1 - SOLICITAÇÕES: C1_QUANT, C1_QTSEGUM
    cTxt += CRLF + 'SC8 - COTACOES: C8_QUANT, C8_QTDCTR, C8_QTSEGUM, C8_PRECO
    cTxt += CRLF + 'SD1 - NOTAS DE ENTRADA: D1_QUANT, D1_QTSEGUM, D1_QTDPEDI, D1_QTDEDEV, D1_VALDEV, D1_VUNIT
    cTxt += CRLF + 'SD3 - MOVIMENTACOES INTERNAS: D3_QUANT, D3_QTSEGUM, D3_PERDA
    cTxt += CRLF + 'SB2 - SALDOS FISICOS E FINANCEIROS: B2_QATU, B2_QFIM, B2_QEMPN, B2_QTSEGUM, B2_RESERVA, B2_QPEDVEN, B2_NAOCLAS, B2_QTNP, B2_QNPT, B2_QTER, B2_QFIM2, B2_QEMPN2, B2_RESERV2, B2_QPEDVE2, B2_QFIMFF, B2_VFIM1, B2_VFIM2, B2_VFIM3, B2_VFIM4, B2_VFIM5, B2_VATU1, B2_VATU2, B2_VATU3, B2_VATU4, B2_VATU5, B2_CM1, B2_CM2, B2_CM3, B2_CM4, B2_CM5
    cTxt += CRLF + 'SB6 - SALDOS PODER TERCEIROS: B6_QUANT, B6_QTSEGUM, B6_QULIB, B6_PRUNIT, B6_SALDO
    cTxt += CRLF + 'SB7 - INVENTARIO: B7_QUANT, B7_QTSEGUM
    cTxt += CRLF + 'SB9 - SALDOS INICIAIS: B9_QINI, B9_QISEGUM, B9_VINI1, B9_VINI2, B9_VINI3, B9_VINI4, B9_VINI5, B9_VINIFF1, B9_VINIFF2, B9_VINIFF3, B9_VINIFF4, B9_VINIFF5
    cTxt += CRLF + 'SB8 - SALDOS POR LOTE: B8_QTDORI, B8_QEMPPRE, B8_SALDO, B8_EMPENHO, B8_QACLASS, B8_QTDORI2, B8_EMPENH2, B8_QEPRE2, B8_QACLAS2
    cTxt += CRLF + 'SBF - SALDOS POR ENDEREÇO: BF_QUANT, BF_EMPENHO, BF_QEMPPRE, BF_QTSEGUM, BF_EMPEN2, BF_QEPRE2
    cTxt += CRLF + 'SBJ - SALDOS INICIAIS POR LOTE: BJ_QINI, BJ_QISEGUM
    cTxt += CRLF + 'SBK - SALDOS INICIAIS POR ENDERECO: BK_QINI, BK_QISEGUM
    cTxt += CRLF + 'AF2 - TAREFAS DO ORÇAMENTO: AF2_QUANT, AF2_KVUNIT
    cTxt += CRLF + 'AF3 - RECUSRSOS DO ORÇAMENTO: AF3_QUANT, AF3_CUSTD
    cTxt += CRLF + 'AF4 - DESPESAS DO ORÇAMENTO: AF4_VALOR
    cTxt += CRLF + 'AF8 - PROJETOS: AF8_VALBDI
    cTxt += CRLF + 'AFA - RECURSOS DO PROJETO: AFA_QUANT, AFA_CUSTD
    cTxt += CRLF + 'AFC - ESTRUTURA DO PROJETO: AFC_QUANT
    cTxt += CRLF + 'SC2 - ORDENS PRODUÇÃO: C2_QUANT, C2_PERDA, C2_QTSEGUM, C2_QUJE
    cTxt += CRLF + 'SBC - PERDA POR OP: BC_QUANT, BC_QTDDEST, BC_QTSEGUM, BC_QTDDES2
    cTxt += CRLF + 'SD4 - EMPENHOS: D4_QSUSP, D4_QTDEORI, D4_QUANT, D4_QTSEGUM
    cTxt += CRLF + 'SH6 - MOVIMENTACAO DA PRODUÇÃO: H6_QTDPROD, H6_QTDPERD, H6_QTDPRO2
    cTxt += CRLF + 'SUB - ORCAMENTOS: UB_QUANT, UB_VRUNITA   
    cTxt += CRLF + 'SDT - ITENS IMPORTADOR XML: DT_QUANT, DT_VUNIT  

    memowrite('\data\campos_casas_decimais.txt',cTxt) 

    IF FT_FUSE('\data\campos_casas_decimais.txt') < 1
        Return aCampos
    EndIF 

    FT_FGOTOP()

    While .not. FT_FEOF()

        cBuffer := FT_FREADLN()
        cTabela := Substr(cBuffer,1,3)
        aAux    := StrToKArr(Substr(cBuffer,AT(':',cBuffer) + 1),',') 
        aadd(aCampos,{cTabela,aAux})

        FT_FSKIP()

    Enddo   

    FT_FUSE()

    FErase('\data\campos_casas_decimais.txt')

Return aCampos
