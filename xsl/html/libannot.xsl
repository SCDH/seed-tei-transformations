<!-- XSLT components for generating an apparatus based on WADM annotations like use in TextAPI

-->
<xsl:package
  name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libannot.xsl"
  package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:annot="http://scdh.wwu.de/transform/annotation#"
  xmlns:common="http://scdh.wwu.de/transform/common#" exclude-result-prefixes="#all" version="3.0">

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/common/libcommon.xsl"
    package-version="0.1.0">
    <xsl:accept component="function" names="common:generate-id#1" visibility="private"/>
  </xsl:use-package>

  <!-- whether to wrap text nodes -->
  <xsl:param name="annot:wrap-text" as="xs:boolean" select="false()"/>

  <!-- a common css class for the span carrying a wrap text node -->
  <xsl:param name="annot:wrapper-class" as="xs:string" select="'source-text'"/>

  <!-- named template for wrapping text nodes -->
  <xsl:template name="annot:text-node" visibility="public">
    <xsl:context-item as="text()" use="required"/>
    <xsl:choose>
      <xsl:when test="$annot:wrap-text">
        <xsl:variable name="id" as="xs:string" select="common:generate-id(.)"/>
        <span>
          <xsl:attribute name="class" select="string-join(($annot:wrapper-class, $id), ' ')"/>
          <xsl:attribute name="id" select="$id || '-wrapper'"/>
          <xsl:copy-of select="."/>
        </span>
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- This generates a class selector for the given nodes. -->
  <xsl:function name="annot:css-selector" as="xs:string" visibility="public">
    <xsl:param name="lemma-text-nodes" as="node()*"/>
    <!-- Should we rather make a selector by IDs: #... ? -->
    <xsl:value-of
      select="$lemma-text-nodes ! common:generate-id(.) ! concat('.', .) => string-join(', ')"/>
  </xsl:function>

</xsl:package>
