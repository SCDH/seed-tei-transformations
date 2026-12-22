<xsl:package
  name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libentity.xsl"
  package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:ent="http://scdh.wwu.de/transform/entity#" xmlns:seed="http://scdh.wwu.de/transform/seed#"
  xmlns:common="http://scdh.wwu.de/transform/common#" xmlns:ref="http://scdh.wwu.de/transform/ref#"
  xmlns:annot="http://scdh.wwu.de/transform/annotation#" exclude-result-prefixes="#all"
  xpath-default-namespace="http://www.tei-c.org/ns/1.0" version="3.0" default-mode="ent:json">

  <xsl:output method="json" media-type="application/ld+json" indent="true"/>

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

  <xsl:variable name="ent:type-id" as="xs:integer" visibility="abstract"/>

  <xsl:variable name="ent:static-class" as="xs:string?" select="()" visibility="public"/>

  <xsl:variable name="ent:label" as="item()?" select="()" visibility="public"/>

  <xsl:variable name="ent:type" as="xs:string*" select="()" visibility="public"/>

  <!-- XPath for getting linked persons -->
  <xsl:variable name="ent:entries-xpath" as="xs:string" visibility="abstract"/>

  <xsl:variable name="ent:class-prefix" as="xs:string" visibility="abstract"/>

  <xsl:variable name="ent:source" as="xs:string" select="$annot:source" visibility="public"/>


  <!-- make as sequence of seed entry maps for linked persons -->
  <xsl:function name="ent:entries" as="map(*)*" visibility="final">
    <xsl:param name="context" as="node()*"/>
    <xsl:param name="entries-xpath" as="xs:string"/>
    <xsl:param name="type" as="xs:integer"/>
    <xsl:sequence select="seed:mk-entries($context, $entries-xpath, $type, seed:lemma-text-nodes#1)"
    />
  </xsl:function>

  <xsl:function name="ent:entries" as="map(*)*" visibility="final">
    <xsl:param name="context" as="node()*"/>
    <xsl:sequence select="ent:entries($context, $ent:entries-xpath, $ent:type-id)"/>
  </xsl:function>

  <xsl:function name="ent:as-annotation" as="map(*)" visibility="final">
    <xsl:param name="entity" as="element()"/>
    <xsl:variable name="body">
      <xsl:call-template name="ent:body">
        <xsl:with-param name="entry" select="$entity"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="class" as="xs:string" select="ent:class-from-entity($entity)"/>
    <xsl:sequence select="annot:annotation(ent:get-id($entity), $body, '.' || $class)"/>
  </xsl:function>

  <!-- get the linked entities
    this implementation works for URLs, samedoc references and TEI custom URLs (prefixDef) in @ref
  -->
  <xsl:function name="ent:get-linked" as="element()*" visibility="public">
    <xsl:param name="entry" as="map(*)"/>
    <xsl:variable name="el" as="element()" select="map:get($entry, 'entry')"/>
    <xsl:sequence select="ref:references-from-attribute($el/@ref) ! ref:dereference(., $el)"/>
  </xsl:function>

  <xsl:function name="ent:class-from-entity" as="xs:string">
    <xsl:param name="entity" as="element()"/>
    <xsl:value-of
      select="$ent:class-prefix || ent:get-id($entity) => lower-case() => replace('[^a-z0-9]', '_')"
    />
  </xsl:function>

  <xsl:function name="ent:get-id" as="xs:string">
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

  <xsl:template name="ent:script" visibility="final">
    <xsl:context-item as="document-node()" use="required"/>
    <xsl:param name="xpath" as="xs:string" select="$ent:entries-xpath"/>
    <xsl:param name="type" as="xs:integer" select="$ent:type-id"/>
    <xsl:param name="annot-type" as="xs:string*" select="$ent:type"/>
    <xsl:param name="label" as="item()?" select="$ent:label"/>
    <xsl:param name="entries" as="map(*)*" select="ent:entries(., $ent:entries-xpath, $type)"/>
    <xsl:param name="id" as="xs:string" select="$ent:source || '#' || $ent:static-class"/>
    <xsl:param name="class" as="xs:string?" select="'.' || $ent:static-class"/>
    <xsl:call-template name="annot:script">
      <xsl:with-param name="id" select="$id"/>
      <xsl:with-param name="type" select="$annot-type"/>
      <xsl:with-param name="label" select="$label"/>
      <xsl:with-param name="annotations"
        select="($entries ! ent:get-linked(.) => common:unique()) ! ent:as-annotation(.)"/>
      <xsl:with-param name="class" select="$class"/>
    </xsl:call-template>
  </xsl:template>


  <!-- a closure over a sequence of entries that serves as a css class resolver -->
  <xsl:function name="ent:class-resolver" as="function (node()) as xs:string*" visibility="final">
    <xsl:param name="entries" as="map(*)*"/>
    <xsl:variable name="entries-by-text-node" as="map(xs:string, xs:string*)"
      select="map:merge($entries ! ent:entries-by-text-node(.), map {'duplicates': 'combine'})"/>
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

  <xsl:function name="ent:entries-by-text-node" as="map(xs:string, xs:string*)" visibility="final">
    <xsl:param name="entry" as="map(*)"/>
    <xsl:variable name="classes" as="xs:string*">
      <xsl:for-each select="$entry => ent:get-linked()">
        <xsl:value-of select="ent:class-from-entity(.)"/>
      </xsl:for-each>
      <xsl:value-of select="$ent:static-class"/>
    </xsl:variable>
    <xsl:map>
      <xsl:for-each select="map:get($entry, 'lemma-text-nodes')">
        <xsl:map-entry key="generate-id(.)" select="$classes"/>
      </xsl:for-each>
    </xsl:map>
  </xsl:function>

  <!-- components for making the annotation body -->

  <xsl:template name="ent:body">
    <xsl:param name="entry" as="element()" required="true"/>
    <span>
      <xsl:apply-templates mode="ent:body-dispatcher" select="$entry"/>
    </span>
  </xsl:template>

  <xsl:mode name="ent:body-dispatcher" on-no-match="deep-skip" visibility="public"/>

  <xsl:mode name="ent:body" on-no-match="shallow-skip" visibility="public"/>


  <!-- for generating JSON output when applying on source file -->

  <xsl:mode name="ent:json" on-no-match="deep-skip" visibility="final"/>

  <xsl:template match="document-node() | node()" mode="ent:json">
    <xsl:variable name="id" as="xs:string" select="$ent:source"/>
    <xsl:variable name="entries" as="map(*)*"
      select="(ent:entries(., $ent:entries-xpath, $ent:type-id) ! ent:get-linked(.) => common:unique()) ! ent:as-annotation(.)"/>
    <xsl:sequence select="annot:page($id, $entries, $ent:type, $ent:label, $ent:static-class)"/>
  </xsl:template>

</xsl:package>
