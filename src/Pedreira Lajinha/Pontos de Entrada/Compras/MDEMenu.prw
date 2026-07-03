#include 'totvs.ch'

/*/{Protheus.doc} U_MDEMENU
    Ponto de entrada para adicao de itens no menu da rotina spedmanife (Manifesto do destino)
    @type  Function
    @author Klaus Wolfgram
    @since 08/01/2026
    @version 1.0
    /*/
Function U_MDEMENU()

    Local aRotAdd   as Array

    aRotAdd         := PARAMIXB[1]
    aadd(aRotAdd,{ "Baixar XML"                                     ,"custom.sigacom.mde.U_BAIXARXML(C00->C00_CHVNFE)" 	,0,2,0,.F.})
    aadd(aRotAdd,{ "Copiar para Importador XML - Fornecedor"        ,"custom.sigacom.mde.U_IMPXML(1,C00->C00_CHVNFE)"   ,0,2,0,.F.})
    aadd(aRotAdd,{ "Copiar para Importador XML - Cliente"           ,"custom.sigacom.mde.U_IMPXML(2,C00->C00_CHVNFE)" 	,0,2,0,.F.})
    aadd(aRotAdd,{ "Copiar para Importador XML - Chave Fornecedor"  ,"custom.sigacom.mde.U_IMPXML(1)" 	                ,0,2,0,.F.})    
    aadd(aRotAdd,{ "Copiar para Importador XML - Chave Cliente"     ,"custom.sigacom.mde.U_IMPXML(2)" 	                ,0,2,0,.F.})
    aadd(aRotAdd,{ "Monitor do Importador de XML"                   ,"U_MONITXML" 	                                    ,0,2,0,.F.})
    aadd(aRotAdd,{ "Imprimir Lista de Notas"                        ,"custom.sigacom.relatorios.manifesto.U_IMPRIMIR()" ,0,2,0,.F.})
    
Return aRotAdd

/*/{Protheus.doc} U_COMXCOL
    Aciona a funcao COLAUTOREAD e SCHEDCOMCOL antes da abertura de COMXCOL
    @type  Function
    @author Klaus Wolfgram
    @since 24/02/2026
    @version 1.0
    /*/
Function U_MONITXML()

    //-- processa a importacao de arquivos XML para tabela CKOCOL
    COLAUTOREAD()

    //-- Aguarda dois segundos para concluir a importacao
    SLEEP(2000)

    //-- processa a geracao de registros SDS e SDT
    SCHEDCOMCOL()

    //-- aguarda dois segundos
    SLEEP(2000)

    //-- filtro para exibir todas as notas
    setMVValue('MTA140I','MV_PAR01','         ' )
    setMVValue('MTA140I','MV_PAR02','999999999' )
    setMVValue('MTA140I','MV_PAR03','   '       )
    setMVValue('MTA140I','MV_PAR04','999'       ) 
    setMVValue('MTA140I','MV_PAR05','      '    )
    setMVValue('MTA140I','MV_PAR06','ZZZZZZ'    )
    setMVValue('MTA140I','MV_PAR07',ctod(space((8))) ) //Nilton
    setMVValue('MTA140I','MV_PAR08',ddatabase   )       
    
    //-- acessa o monitor do importador de XML
Return COMXCOL()
