#include 'totvs.ch'

/*/{Protheus.doc} User Function F150ORD
    Ponto de entrada para alteracao do indice de busca do arquivo SE1. 
    Usado neste caso para ajuste no parametro MV_PAR03, referente ao arquivo de configuracao de cnab.
    @type  User Function
    @author Klaus Wolfgram
    @since 14/02/2020
    @version 1.0
    /*/
User Function F150ORD

    IF SEE->EE_CODIGO == '341' .And. (AllTrim(MV_PAR03) == '.' .Or. Empty(MV_PAR03) .Or. .Not. File('\system\' + AllTrim(MV_PAR03)))
        MV_PAR03 := 'ITAU.REM'
    ElseIF SA6->A6_COD == '237' .And. (AllTrim(MV_PAR03) == '.' .Or. Empty(MV_PAR03) .Or. .Not. File('\system\' + AllTrim(MV_PAR03)))
        MV_PAR03 := 'BRADESCO.REM'
    ElseIF SA6->A6_COD == '104' .And. (AllTrim(MV_PAR03) == '.' .Or. Empty(MV_PAR03) .Or. .Not. File('\system\' + AllTrim(MV_PAR03)))
        MV_PAR03 := 'CEF.2RE'     
    EndIF
    
Return 5
