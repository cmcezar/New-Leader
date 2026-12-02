#include 'protheus.ch'
#include 'parmtype.ch'
#include 'topconn.CH'

//---------------------------------------------------------------------------
/*/{Protheus.doc} NLESTR01
// Lista de produtos para contagem do inventário.
@author Claudio Macedo
@since 27/11/2026
@version 1.0
@type Function
/*/
//---------------------------------------------------------------------------
User Function NLESTR01()

Local oReport := Nil
Local cPerg:= Padr('NLESTR01',10)
	
Pergunte(cPerg,.F.)	          	

oReport := RptDef(cPerg)
oReport:PrintDialog()

Return
 
//---------------------------------------------------------------------------
/*/{Protheus.doc} RptDef
//TODO Descrição auto-gerada.
@author Claudio Macedo
@since 27/11/2026
@version 1.0
@param cNome - Nome do relatório
/*/
//---------------------------------------------------------------------------
Static Function RptDef(cPerg)

Local cAliasSB2 := GetNextAlias()
Local cTitulo   := 'Produtos para contagem do inventário'
Local oReport   := Nil
Local oSection1 := Nil

oReport := TReport():New('NLESTR01',cTitulo,'NLESTR01',{|oReport| ReportPrint(oReport, @cAliasSB2)},cTitulo)

oReport:SetLandscape()    
oReport:SetTotalInLine(.T.)
oReport:cFontBody := 'Courier New'
oReport:nFontBody := 8 
oReport:nLineHeight := 40
oReport:SetColSpace(2)
oReport:SetLeftMargin(2)

//New(oParent,cTitle,uTable,aOrder,lLoadCells,lLoadOrder,uTotalText,lTotalInLine,lHeaderPage,lHeaderBreak,lPageBreak,lLineBreak,nLeftMargin,lLineStyle,nColSpace,lAutoSize,cCharSeparator,nLinesBefore,nCols,nClrBack,nClrFore,nPercentage)
oSection1:= TRSection():New(oReport, 'Produtos', cAliasSB2, , .F., .T.)

//New(oParent,cName,cAlias,cTitle,cPicture,nSize,lPixel,bBlock,cAlign,lLineBreak,cHeaderAlign,lCellBreak,nColSpace,lAutoSize,nClrBack,nClrFore,lBold)

TRCell():New(oSection1,'B2_COD'    , cAliasSB2, 'Produto'  , '@!', 15)
TRCell():New(oSection1,'B2_LOCAL'  , cAliasSB2, 'Armazém'  , '@!',  2)
TRCell():New(oSection1,'BF_LOCALIZ', cAliasSB2, 'Endereço' , '@!', 15)
TRCell():New(oSection1,'CONTAGEM'  , cAliasSB2, 'Contagem' , '@E 999,999.999', 11)
TRCell():New(oSection1,'DATA'      , cAliasSB2, 'Data'     , '@!', 10)
TRCell():New(oSection1,'DOC'       , cAliasSB2, 'Documento', '@!',  9)
TRCell():New(oSection1,'B1_DESC'   , cAliasSB2, 'Descrição do Produto', '@!', 60)
TRCell():New(oSection1,'B2_QATU'   , cAliasSB2, 'Saldo Atual'         , '@E 999,999.999', 11)
TRCell():New(oSection1,'B1_UM'     , cAliasSB2, 'UM'         , '@!',  2)
TRCell():New(oSection1,'B1_MSBLQL' , cAliasSB2, 'Bloqueado'  , '@!',  1)
TRCell():New(oSection1,'B9_CM1'    , cAliasSB2, 'Custo Médio', '@E 999,999.9999', 12)

Return(oReport)
 
//---------------------------------------------------------------------------
/*/{Protheus.doc} ReportPrint
//Imprime o relatório.
@author Claudio Macedo
@since 27/11/2026
@version 1.0
/*/
//---------------------------------------------------------------------------
Static Function ReportPrint(oReport, cAliasSB2)

Local oSection1 := oReport:Section(1)

If mv_par07 = 1

	oSection1:BeginQuery()

	BeginSQL Alias cAliasSB2

		SELECT B2_LOCAL, B2_COD, B2_QATU, '' AS BF_LOCALIZ, B1_MSBLQL, B1_DESC, B1_UM, B9_CM1
		FROM %Table:SB2% SB2 
			INNER JOIN %Table:SB1% SB1 ON
					B1_FILIAL = %xFilial:SB1%
				AND B1_COD = B2_COD
				AND B1_LOCALIZ <> 'S'
				AND SB1.%notdel% 
			INNER JOIN %Table:SB9% SB9 ON
					B9_FILIAL = %xFilial:SB9%
				AND B9_COD   = B2_COD
				AND B9_LOCAL = B2_LOCAL
				AND B9_DATA = %Exp:Dtos(mv_par10)%
				AND SB9.%notdel% 
		WHERE B2_FILIAL = %xFilial:SB2%
			AND B2_LOCAL BETWEEN %Exp:mv_par01% AND %Exp:mv_par02%
			AND B2_COD BETWEEN %Exp:mv_par03% AND %Exp:mv_par04%
			AND SB2.%notdel% 

	EndSQL
		
	oSection1:EndQuery()	

ElseIf mv_par07 = 2

	oSection1:BeginQuery()

	BeginSQL Alias cAliasSB2

		SELECT BF_LOCAL AS B2_LOCAL, BF_PRODUTO AS B2_COD, BF_QUANT AS B2_QATU, BF_LOCALIZ, B1_MSBLQL, B1_DESC, B1_UM, B9_CM1
		FROM %Table:SBF% SBF 
			INNER JOIN %Table:SB1% SB1 ON
					B1_COD = BF_PRODUTO
				AND B1_LOCALIZ = 'S'
				AND SB1.%notdel% 
			INNER JOIN %Table:SB9% SB9 ON
					B9_FILIAL = %xFilial:SB9%
				AND B9_COD   = BF_PRODUTO
				AND B9_LOCAL = BF_LOCAL
				AND B9_DATA  = %Exp:Dtos(mv_par10)%
				AND SB9.%notdel% 
		WHERE SBF.%notdel% 
			AND BF_LOCAL BETWEEN %Exp:mv_par01% AND %Exp:mv_par02%
			AND BF_PRODUTO BETWEEN %Exp:mv_par03% AND %Exp:mv_par04%
			AND BF_LOCALIZ BETWEEN %Exp:mv_par08% AND %Exp:mv_par09%

		ORDER BY BF_LOCALIZ
	EndSQL
		
	oSection1:EndQuery()	

Else 

	oSection1:BeginQuery()

	BeginSQL Alias cAliasSB2

		SELECT B2_LOCAL, B2_COD, B2_QATU, '' AS BF_LOCALIZ, B1_MSBLQL, B1_DESC, B1_UM, B9_CM1
		FROM %Table:SB2% SB2 
			INNER JOIN %Table:SB1% SB1 ON
					B1_COD = B2_COD
				AND B1_LOCALIZ <> 'S'
				AND SB1.%notdel% 
			INNER JOIN %Table:SB9% SB9 ON
					B9_FILIAL = %xFilial:SB9%
				AND B9_COD   = B2_COD
				AND B9_LOCAL = B2_LOCAL
				AND B9_DATA = %Exp:Dtos(mv_par10)%
				AND SB9.%notdel% 
		WHERE SB2.%notdel% 
			AND B2_LOCAL BETWEEN %Exp:mv_par01% AND %Exp:mv_par02%
			AND B2_COD BETWEEN %Exp:mv_par03% AND %Exp:mv_par04%

		UNION ALL

		SELECT BF_LOCAL, BF_PRODUTO, BF_QUANT, BF_LOCALIZ, B1_MSBLQL, B1_DESC, B1_UM, B9_CM1
		FROM %Table:SBF% SBF 
			INNER JOIN %Table:SB1% SB1 ON
					B1_COD = BF_PRODUTO
				AND B1_LOCALIZ = 'S'
				AND SB1.%notdel% 
			INNER JOIN %Table:SB9% SB9 ON
					B9_FILIAL = %xFilial:SB9%
				AND B9_COD   = BF_PRODUTO
				AND B9_LOCAL = BF_LOCAL
				AND B9_DATA  = %Exp:Dtos(mv_par10)%
				AND SB9.%notdel% 
		WHERE SBF.%notdel% 
			AND BF_LOCAL BETWEEN %Exp:mv_par01% AND %Exp:mv_par02%
			AND BF_PRODUTO BETWEEN %Exp:mv_par03% AND %Exp:mv_par04%

		ORDER BY BF_LOCALIZ
	EndSQL
		
	oSection1:EndQuery()	

Endif 

oReport:SetMeter((cAliasSB2)->(LastRec()))	

(cAliasSB2)->(dbGoTop())

oSection1:Init()
 
While !(cAliasSB2)->(Eof())
	
	If oReport:Cancel()
		Exit
	EndIf

	oReport:IncMeter()
					
	oSection1:Cell('DATA'):SetValue(Alltrim((Dtoc(mv_par05))))
	oSection1:Cell('DOC'):SetValue(Alltrim((mv_par06)))

	oSection1:Printline()

	(cAliasSB2)->(dbSkip())	

EndDo		

oSection1:Finish()

(cAliasSB2)->(dbCloseArea())

Return


