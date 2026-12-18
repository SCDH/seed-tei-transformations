<xsl:package
  name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libplace.xsl"
  package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:ent="http://scdh.wwu.de/transform/entity#"
  xmlns:place="http://scdh.wwu.de/transform/place#" xmlns:i18n="http://scdh.wwu.de/transform/i18n#"
  exclude-result-prefixes="#all" xpath-default-namespace="http://www.tei-c.org/ns/1.0" version="3.0"
  default-mode="ent:json">

  <xsl:output method="json" media-type="application/ld+json" indent="true"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libi18n.xsl"
    package-version="0.1.0"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libentity.xsl"
    package-version="1.0.0">

    <xsl:accept component="mode" names="ent:json" visibility="final"/>

    <xsl:override>

      <xsl:variable name="ent:entries-xpath" as="xs:string">
        <xsl:value-of>
          <xsl:text>descendant::placeName[@ref]</xsl:text>
          <xsl:text>| descendant::rs[@type = 'place'][@ref]</xsl:text>
        </xsl:value-of>
      </xsl:variable>

      <xsl:variable name="ent:type-id" as="xs:integer" select="11"/>

      <xsl:variable name="ent:class-prefix" as="xs:string" select="'place-'"/>

      <xsl:variable name="ent:static-class" as="xs:string?" select="'annot-place'"/>

      <xsl:variable name="ent:label" as="item()?" select="'Places'"/>

      <xsl:variable name="ent:type" as="xs:string*" select="'Places'"/>

      <xsl:template mode="ent:body-dispatcher" match="place">
        <span class="place-names">
          <xsl:apply-templates mode="ent:body" select="placeName"/>
        </span>
      </xsl:template>

      <xsl:template mode="ent:body" match="placeName">
        <span class="name" lang="{i18n:language(.)}" dir="{i18n:language-direction(.)}">
          <xsl:apply-templates mode="ent:body"/>
        </span>
      </xsl:template>

      <xsl:template mode="ent:body" match="text()">
        <xsl:sequence select="."/>
      </xsl:template>

    </xsl:override>
  </xsl:use-package>

  <!-- re-export under different name -->

  <xsl:function name="place:entries" as="map(*)*" visibility="final">
    <xsl:param name="context" as="node()*"/>
    <xsl:param name="entries-xpath" as="xs:string"/>
    <xsl:param name="type" as="xs:integer"/>
    <xsl:sequence select="ent:entries($context, $entries-xpath, $type)"/>
  </xsl:function>

  <xsl:function name="place:entries" as="map(*)*" visibility="final">
    <xsl:param name="context" as="node()*"/>
    <xsl:sequence select="ent:entries($context, $ent:entries-xpath, $ent:type-id)"/>
  </xsl:function>


  <xsl:function name="place:class-resolver" as="function (node()) as xs:string*" visibility="final">
    <xsl:param name="entries" as="map(*)*"/>
    <xsl:sequence select="ent:class-resolver($entries)"/>
  </xsl:function>

  <xsl:template name="place:script" visibility="final">
    <xsl:context-item as="document-node()" use="required"/>
    <xsl:param name="xpath" as="xs:string" select="$ent:entries-xpath"/>
    <xsl:param name="type" as="xs:integer" select="$ent:type-id"/>
    <xsl:param name="annot-type" as="xs:string*" select="$ent:type"/>
    <xsl:param name="label" as="item()?" select="$ent:label"/>
    <xsl:param name="entries" as="map(*)*" select="ent:entries(., $ent:entries-xpath, $type)"/>
    <xsl:param name="id" as="xs:string" select="$ent:source || '#' || $ent:static-class"/>
    <xsl:param name="class" as="xs:string?" select="'.' || $ent:static-class"/>
    <xsl:call-template name="ent:script">
      <xsl:with-param name="xpath" select="$xpath"/>
      <xsl:with-param name="type" select="$type"/>
      <xsl:with-param name="annot-type" select="$annot-type"/>
      <xsl:with-param name="label" select="$label"/>
      <xsl:with-param name="entries" select="$entries"/>
      <xsl:with-param name="id" select="$id"/>
      <xsl:with-param name="class" select="$class"/>
    </xsl:call-template>
  </xsl:template>

</xsl:package>
