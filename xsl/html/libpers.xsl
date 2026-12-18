<xsl:package
  name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libpers.xsl"
  package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:pers="http://scdh.wwu.de/transform/person#" xmlns:seed="http://scdh.wwu.de/transform/seed#"
  xmlns:common="http://scdh.wwu.de/transform/common#" xmlns:ref="http://scdh.wwu.de/transform/ref#"
  xmlns:i18n="http://scdh.wwu.de/transform/i18n#"
  xmlns:annot="http://scdh.wwu.de/transform/annotation#" exclude-result-prefixes="#all"
  xpath-default-namespace="http://www.tei-c.org/ns/1.0" version="3.0">

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/common/libentry2.xsl"
    package-version="1.0.0"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/common/libcommon.xsl"
    package-version="0.1.0"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libannot.xsl"
    package-version="1.0.0"> </xsl:use-package>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/common/libref.xsl"
    package-version="1.0.0"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libi18n.xsl"
    package-version="0.1.0"/>

  <xsl:param name="pers:type-id" as="xs:integer" select="10" static="true"/>

  <xsl:variable name="pers:static-class" as="xs:string?" select="'annot-person'"/>

  <xsl:variable name="pers:label" as="item()?" select="'Persons'" visibility="public"/>

  <xsl:variable name="pers:type" as="xs:string*" select="'Persons'"/>

  <!-- XPath for getting linked persons -->
  <xsl:variable name="pers:entries-xpath" as="xs:string" visibility="public">
    <xsl:value-of>
      <xsl:text>descendant::persName[@ref]</xsl:text>
      <xsl:text>| descendant::rs[@type = 'person'][@ref]</xsl:text>
    </xsl:value-of>
  </xsl:variable>

  <!-- make as sequence of seed entry maps for linked persons -->
  <xsl:function name="pers:entries" as="map(*)*" visibility="final">
    <xsl:param name="context" as="node()*"/>
    <xsl:param name="entries-xpath" as="xs:string"/>
    <xsl:param name="type" as="xs:integer"/>
    <xsl:sequence select="seed:mk-entries($context, $entries-xpath, $type, seed:lemma-text-nodes#1)"
    />
  </xsl:function>

  <xsl:function name="pers:entries" as="map(*)*" visibility="final">
    <xsl:param name="context" as="node()*"/>
    <xsl:sequence select="pers:entries($context, $pers:entries-xpath, $pers:type-id)"/>
  </xsl:function>

  <xsl:function name="pers:as-annotation" as="map(*)" visibility="final">
    <xsl:param name="entity" as="element()"/>
    <xsl:variable name="body">
      <xsl:call-template name="pers:body">
        <xsl:with-param name="entry" select="$entity"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="class" as="xs:string" select="pers:class-from-entity($entity)"/>
    <xsl:sequence select="annot:annotation(pers:get-id($entity), $body, '.' || $class)"/>
  </xsl:function>

  <!-- get the linked entities
    this implementation works for URLs, samedoc references and TEI custom URLs (prefixDef) in @ref
  -->
  <xsl:function name="pers:get-linked" as="element()*" visibility="public">
    <xsl:param name="entry" as="map(*)"/>
    <xsl:variable name="el" as="element()" select="map:get($entry, 'entry')"/>
    <xsl:sequence select="ref:references-from-attribute($el/@ref) ! ref:dereference(., $el)"/>
  </xsl:function>

  <xsl:variable name="pers:class-prefix" as="xs:string" select="'person-'"/>

  <xsl:function name="pers:class-from-entity" as="xs:string">
    <xsl:param name="entity" as="element()"/>
    <xsl:value-of
      select="$pers:class-prefix || pers:get-id($entity) => lower-case() => replace('[^a-z0-9]', '_')"
    />
  </xsl:function>

  <xsl:function name="pers:get-id" as="xs:string">
    <xsl:param name="entity" as="element()"/>
    <xsl:choose>
      <xsl:when test="$entity/@xml:id">
        <xsl:value-of select="$entity/@xml:id"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:sequence select="generate-id($entity)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xsl:template name="pers:script" visibility="final">
    <xsl:context-item as="document-node()" use="required"/>
    <xsl:param name="xpath" as="xs:string" select="$pers:entries-xpath"/>
    <xsl:param name="type" as="xs:integer" select="$pers:type-id"/>
    <xsl:param name="annot-type" as="xs:string*" select="$pers:type"/>
    <xsl:param name="label" as="item()?" select="$pers:label"/>
    <xsl:param name="entries" as="map(*)*" select="pers:entries(., $pers:entries-xpath, $type)"/>
    <xsl:param name="id" as="xs:string" select="$annot:source || '#' || $pers:static-class"/>
    <xsl:param name="class" as="xs:string?" select="'.' || $pers:static-class"/>
    <xsl:call-template name="annot:script">
      <xsl:with-param name="id" select="$id"/>
      <xsl:with-param name="type" select="$annot-type"/>
      <xsl:with-param name="label" select="$label"/>
      <xsl:with-param name="annotations"
        select="($entries ! pers:get-linked(.) => common:unique()) ! pers:as-annotation(.)"/>
      <xsl:with-param name="class" select="$class"/>
    </xsl:call-template>
  </xsl:template>


  <!-- a closure over a sequence of entries that serves as a css class resolver -->
  <xsl:function name="pers:class-resolver" as="function (node()) as xs:string*" visibility="final">
    <xsl:param name="entries" as="map(*)*"/>
    <xsl:variable name="entries-by-text-node" as="map(xs:string, xs:string*)"
      select="map:merge($entries ! pers:entries-by-text-node(.), map {'duplicates': 'combine'})"/>
    <xsl:message>
      <xsl:text>pers entries resolver setup up for </xsl:text>
      <xsl:value-of select="map:size($entries-by-text-node)"/>
      <xsl:text> text nodes: </xsl:text>
      <xsl:value-of select="map:keys($entries-by-text-node)"/>
    </xsl:message>
    <xsl:sequence select="function ($node as node()) as xs:string* {
      map:get($entries-by-text-node, generate-id($node))
      }"/>
  </xsl:function>

  <xsl:function name="pers:entries-by-text-node" as="map(xs:string, xs:string*)" visibility="final">
    <xsl:param name="entry" as="map(*)"/>
    <xsl:variable name="classes" as="xs:string*">
      <xsl:for-each select="$entry => pers:get-linked()">
        <xsl:value-of select="pers:class-from-entity(.)"/>
      </xsl:for-each>
      <xsl:value-of select="$pers:static-class"/>
    </xsl:variable>
    <xsl:map>
      <xsl:for-each select="map:get($entry, 'lemma-text-nodes')">
        <xsl:map-entry key="generate-id(.)" select="$classes"/>
      </xsl:for-each>
    </xsl:map>
  </xsl:function>

  <!-- components for making the annotation body -->

  <xsl:template name="pers:body">
    <xsl:param name="entry" as="element()" required="true"/>
    <span>
      <xsl:apply-templates mode="pers:body-dispatcher" select="$entry"/>
    </span>
  </xsl:template>

  <xsl:mode name="pers:body-dispatcher" on-no-match="deep-skip"/>

  <xsl:mode name="pers:body" on-no-match="shallow-skip"/>

  <xsl:template mode="pers:body-dispatcher" match="person">
    <span class="person-names">
      <xsl:apply-templates mode="pers:body" select="persName"/>
    </span>
  </xsl:template>

  <xsl:template mode="pers:body" match="persName">
    <span class="person-name" lang="{i18n:language(.)}" dir="{i18n:language-direction(.)}">
      <xsl:apply-templates mode="pers:body"/>
    </span>
  </xsl:template>

  <xsl:template mode="pers:body" match="text()">
    <xsl:sequence select="."/>
  </xsl:template>

</xsl:package>
